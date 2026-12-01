//
//  SpreadsheetXMLParser.swift
//  SpreadsheetXMLViewer
//
//  Created by Claude/Daryl Cox on 11/19/2025.
//  Copyright © JustMacApps 2023-2026. All rights reserved.
//

import JmEntityInfo
import Foundation

@JmEntityInfo(vers:"v1.0501")
class SpreadsheetXMLParser:NSObject 
{

    //  struct ClassInfo
    //  {
        //  static let sClsId        = "SpreadsheetXMLParser"
        //  static let sClsVers      = "v1.0205"
        //  static let sClsDisp      = sClsId+".("+sClsVers+"): "
        //  static let sClsCopyRight = "Copyright © JustMacApps 2023-2026. All rights reserved."
        //  static let bClsTrace     = true
        //  static let bClsFileLog   = true
    //  }

    // MARK: - Parser State...

    private var workbook:SpreadsheetXMLWorkbook?          = nil
    private var currentWorksheet:SpreadsheetXMLWorksheet? = nil
    private var currentRow:SpreadsheetXMLRow?             = nil
    private var currentCell:SpreadsheetXMLCell?           = nil
    private var currentElementValue:String                = ""

    private var currentRowIndex:Int                       = 0
    private var currentColumnIndex:Int                    = 0
    private var maxColumnIndex:Int                        = 0

    // Element tracking...

    private var isInWorkbook:Bool                         = false
    private var isInWorksheet:Bool                        = false
    private var isInTable:Bool                            = false
    private var isInRow:Bool                              = false
    private var isInCell:Bool                             = false
    private var isInData:Bool                             = false

    private var parseError:Error?                         = nil

    // <<CHICKEN-TRACKS>> (2026-10-05) Style/layout capture state (for faithful .xlsx conversion)...
    private var currentStyleID:String?                    = nil
    private var currentStyle:SpreadsheetXMLStyle?         = nil
    private var currentColumnLayoutIndex:Int              = 0
    private var bFreezePanes:Bool                         = false
    private var iSplitHorizontal:Int                      = 0
    private var iSplitVertical:Int                        = 0

    // <<CHICKEN-TRACKS>> (2026-10-13) Conditional-formatting capture state (see SpreadsheetXMLConditionalFormat)...
    private var bInConditionalFormat:Bool                 = false
    private var currentCFFormat:SpreadsheetXMLConditionalFormat? = nil
    private var currentCFCondition:SpreadsheetXMLCondition?      = nil
    private var sCFField:String?                          = nil
    private var sCFText:String                            = ""

    // MARK: - Public Parse Method...

    func parse(url:URL)->Result<SpreadsheetXMLWorkbook, Error> 
    {

        //  let sCurrMethod:String     = #function
        //  let sCurrMethodDisp:String = "\(ClassInfo.sClsDisp)'\(sCurrMethod)':"
        let sCurrMethodDisp:String = #JmCurrentMethodInfo

        appLogMsg("\(sCurrMethodDisp) Invoked - parsing file at URL: [\(url.path)]...")

        // Initialize parsing state...

        self.resetParserState()

        // Create workbook...

        workbook                        = SpreadsheetXMLWorkbook()

        workbook?.fileName              = url.lastPathComponent
        workbook?.fileURL               = url
        workbook?.parseDate             = Date()

        guard let originalData = try? Data(contentsOf:url) 
        else 
        {
            let error = NSError(domain:  "SpreadsheetXMLParser",
                                code:    1001,
                                userInfo:[NSLocalizedDescriptionKey:"Failed to read file at URL: [\(url.path)]..."])

            appLogMsg("\(sCurrMethodDisp) ERROR: Failed to read file data...")

            return .failure(error)
        }

        appLogMsg("\(sCurrMethodDisp) File data loaded, size: [\(originalData.count)] bytes...")

        // <<CHICKEN-TRACKS>> (2026-10-07) A SpreadsheetML file whose download/copy was CUT SHORT (seen: a Safari-on-iPad download of a
        //                    58.8MB BigTest .xls stopped 9,056 bytes early, mid-tag) used to surface as a bare XML parse error. Say what
        //                    is really wrong instead: the file starts a <Workbook> but never closes it.
        if (Self.isTruncatedWorkbook(originalData))
        {
            let sMsg:String = "This file looks incomplete - it ends partway through (\(originalData.count) bytes) without its closing </Workbook> tag, so the download or copy was probably cut short. Download or copy it again, then import it again."

            appLogMsg("\(sCurrMethodDisp) ERROR: \(sMsg)")

            return .failure(NSError(domain:  "SpreadsheetXMLParser",
                                    code:    SpreadsheetXMLParser.iTruncatedFileErrorCode,
                                    userInfo:[NSLocalizedDescriptionKey:sMsg]))
        }

        // Pre-process XML to fix common issues (defensive programming)...

        let data = self.preprocessXMLData(originalData)

        if (data.count != originalData.count)
        {
            appLogMsg("\(sCurrMethodDisp) XML pre-processing made changes - original: [\(originalData.count)] bytes, fixed: [\(data.count)] bytes...")
        }

        // Create and configure XML parser...

        let xmlParser:XMLParser                 = XMLParser(data:data)

        xmlParser.delegate                      = self
        xmlParser.shouldProcessNamespaces       = true
        xmlParser.shouldReportNamespacePrefixes = true

        // Parse the XML...

        let success = xmlParser.parse()

        if !success 
        {
            if let parseError = parseError 
            {
                appLogMsg("\(sCurrMethodDisp) Parse failed with error: [\(parseError.localizedDescription)]...")

                return .failure(parseError)
            }
            else if let xmlError = xmlParser.parserError 
            {
                appLogMsg("\(sCurrMethodDisp) Parse failed with XML error: [\(xmlError.localizedDescription)]...")

                return .failure(xmlError)
            }
            else 
            {
                let unknownError = NSError(domain:  "SpreadsheetXMLParser",
                                           code:    1002,
                                           userInfo:[NSLocalizedDescriptionKey:"Unknown parsing error occurred"])

                appLogMsg("\(sCurrMethodDisp) Parse failed with unknown error...")

                return .failure(unknownError)
            }
        }

        guard let finalWorkbook = workbook 
        else 
        {
            let error = NSError(domain:  "SpreadsheetXMLParser",
                                code:    1003,
                                userInfo:[NSLocalizedDescriptionKey:"No workbook data was parsed..."])

            appLogMsg("\(sCurrMethodDisp) ERROR: Workbook is nil after parsing...")

            return .failure(error)
        }

        appLogMsg("\(sCurrMethodDisp) Successfully parsed workbook with [\(finalWorkbook.worksheets.count)] worksheet(s)...")

        for (index, sheet) in finalWorkbook.worksheets.enumerated() 
        {
            appLogMsg("\(sCurrMethodDisp)   Worksheet [\(index)]: '\(sheet.name)' - [\(sheet.rowCount)] rows, [\(sheet.columnCount)] columns...")
        }

        return .success(finalWorkbook)

    }   // End of func parse(url:URL)->Result<SpreadsheetXMLWorkbook, Error>.

    // MARK: - Private Helper Methods

    // <<CHICKEN-TRACKS>> v1.0501 (2026-12-01) - memory pressure: this used to turn the WHOLE file into a String and back (~110MB+ of
    // extra copies for a ~56MB BigTest report) to change a few bytes in the first line.  It now looks only at the file's head, as
    // bytes: nothing to fix -> the original Data is returned untouched (no copy); something to fix -> only the XML declaration is
    // converted, and ONE patched copy is built.  Behaviour/log messages are otherwise as before.  The retired String version is
    // commented out below this function.

    private func preprocessXMLData(_ data:Data)->Data
    {

        //  let sCurrMethod:String     = #function
        //  let sCurrMethodDisp:String = "\(ClassInfo.sClsDisp)'\(sCurrMethod)':"
        let sCurrMethodDisp:String = #JmCurrentMethodInfo

        appLogMsg("\(sCurrMethodDisp) Pre-processing XML data...")

        // A UTF-8 BOM (Byte Order Mark), if present, is skipped (and removed below)...

        let dataByteOrderMark:Data  = Data([0xEF, 0xBB, 0xBF])
        let bHasByteOrderMark:Bool  = data.starts(with:dataByteOrderMark)
        let iBodyStart:Data.Index   = data.startIndex + (bHasByteOrderMark ? dataByteOrderMark.count : 0)

        var madeChanges:Bool            = false
        var iDeclarationEnd:Data.Index  = iBodyStart
        var sFixedDeclaration:String?   = nil

        // Fix 1: Malformed XML declaration - missing space between attributes...
        // Example: <?xml version="1.0"encoding="UTF-8"?>
        // Should be: <?xml version="1.0" encoding="UTF-8"?>
        // Simple approach: Replace "encoding= with " encoding= (add space)

        let dataHead:Data = data[iBodyStart..<data.endIndex].prefix(1024)    // a slice - shares 'data' indices, no copy

        if (dataHead.starts(with:Data("<?xml".utf8)))
        {
            // Find the XML declaration...

            if let rangeDeclarationEnd = dataHead.range(of:Data("?>".utf8))
            {
                if let declaration:String = String(data:data[iBodyStart..<rangeDeclarationEnd.upperBound], encoding:.utf8)
                {
                    // Check if encoding attribute is missing space...

                    if (declaration.contains("\"encoding=") ||
                        declaration.contains("'encoding="))
                    {
                        appLogMsg("\(sCurrMethodDisp) Found malformed XML declaration (missing space before encoding)...")

                        // Simple fix: Replace "encoding= with " encoding= (add space before encoding)...

                        var fixedDeclaration:String = declaration
                            .replacingOccurrences(of:"\"encoding=", with:"\" encoding=")
                            .replacingOccurrences(of:"'encoding=",  with:"' encoding=")

                        // Also handle version="X.X"standalone= case...

                        fixedDeclaration = fixedDeclaration
                            .replacingOccurrences(of:"\"standalone=", with:"\" standalone=")
                            .replacingOccurrences(of:"'standalone=",  with:"' standalone=")

                        sFixedDeclaration = fixedDeclaration
                        iDeclarationEnd   = rangeDeclarationEnd.upperBound
                        madeChanges       = true

                        appLogMsg("\(sCurrMethodDisp) Fixed malformed XML declaration...")

                        // Verify the fix worked...

                        if (!fixedDeclaration.contains(" encoding=") &&
                             fixedDeclaration.contains("encoding="))
                        {
                            appLogMsg("\(sCurrMethodDisp) WARNING: XML declaration STILL missing space before encoding attribute after fix attempt...")
                        }
                        else if (fixedDeclaration.contains(" encoding="))
                        {
                            appLogMsg("\(sCurrMethodDisp) Verified: XML declaration now properly formatted...")
                        }
                    }
                }
                else
                {
                    appLogMsg("\(sCurrMethodDisp) WARNING: Could not convert the XML declaration to a UTF-8 string, leaving it as-is...")
                }
            }
        }

        // Fix 2: Remove any BOM (Byte Order Mark) that might cause issues...

        if (bHasByteOrderMark)
        {
            appLogMsg("\(sCurrMethodDisp) Removing BOM from XML data...")

            madeChanges = true
        }

        if (madeChanges == false)
        {
            appLogMsg("\(sCurrMethodDisp) XML pre-processing completed - no changes needed...")

            return data
        }

        // Build the ONE patched copy: (fixed declaration, when there is one) + everything after it...

        var processedData:Data = Data()

        processedData.reserveCapacity(data.count + 16)

        if let sFixedDeclaration = sFixedDeclaration
        {
            processedData.append(contentsOf:sFixedDeclaration.utf8)
        }

        processedData.append(data[iDeclarationEnd..<data.endIndex])

        appLogMsg("\(sCurrMethodDisp) XML pre-processing completed with modifications...")

        return processedData

    }   // End of private func preprocessXMLData(_ data:Data)->Data.

    // <<CHICKEN-TRACKS>> v1.0501 - retired String round-trip version, kept per the no-deletion policy:
    //
    //private func preprocessXMLData(_ data:Data)->Data
    //{
    //
    //    //  let sCurrMethod:String     = #function
    //    //  let sCurrMethodDisp:String = "\(ClassInfo.sClsDisp)'\(sCurrMethod)':"
    //    let sCurrMethodDisp:String = #JmCurrentMethodInfo
    //
    //    appLogMsg("\(sCurrMethodDisp) Pre-processing XML data...")
    //
    //    // Convert to string for manipulation...
    //
    //    guard var xmlString = String(data:data, encoding:.utf8)
    //    else 
    //    {
    //        appLogMsg("\(sCurrMethodDisp) WARNING: Could not convert data to UTF-8 string, returning original data...")
    //
    //        return data
    //    }
    //
    //    var madeChanges:Bool = false
    //
    //    // Fix 1: Malformed XML declaration - missing space between attributes...
    //    // Example: <?xml version="1.0"encoding="UTF-8"?>
    //    // Should be: <?xml version="1.0" encoding="UTF-8"?>
    //    // Simple approach: Replace "encoding= with " encoding= (add space)
    //
    //    if (xmlString.hasPrefix("<?xml"))
    //    {
    //        // Find the XML declaration...
    //
    //        if let declarationEnd = xmlString.range(of:"?>")
    //        {
    //            let declarationRange = xmlString.startIndex..<declarationEnd.upperBound
    //            let declaration      = String(xmlString[declarationRange])
    //
    //            // Check if encoding attribute is missing space...
    //
    //            if (declaration.contains("\"encoding=") || 
    //                declaration.contains("'encoding="))
    //            {
    //                appLogMsg("\(sCurrMethodDisp) Found malformed XML declaration (missing space before encoding)...")
    //
    //                // Simple fix: Replace "encoding= with " encoding= (add space before encoding)...
    //
    //                var fixedDeclaration = declaration
    //                    .replacingOccurrences(of:"\"encoding=", with:"\" encoding=")
    //                    .replacingOccurrences(of:"'encoding=",  with:"' encoding=")
    //
    //                // Also handle version="X.X"standalone= case...
    //
    //                fixedDeclaration = fixedDeclaration
    //                    .replacingOccurrences(of:"\"standalone=", with:"\" standalone=")
    //                    .replacingOccurrences(of:"'standalone=",  with:"' standalone=")
    //
    //                // Replace the declaration in the XML string...
    //
    //                xmlString.replaceSubrange(declarationRange, with:fixedDeclaration)
    //
    //                madeChanges = true
    //
    //                appLogMsg("\(sCurrMethodDisp) Fixed malformed XML declaration...")
    //            }
    //        }
    //    }
    //
    //    // Fix 2: Remove any BOM (Byte Order Mark) that might cause issues...
    //
    //    if (xmlString.hasPrefix("\u{FEFF}"))
    //    {
    //        appLogMsg("\(sCurrMethodDisp) Removing BOM from XML string...")
    //
    //        xmlString.removeFirst()
    //
    //        madeChanges = true
    //    }
    //
    //    // Fix 3: Validate the XML declaration was properly fixed...
    //
    //    if (xmlString.hasPrefix("<?xml") && madeChanges)
    //    {
    //        // Verify the fix worked...
    //
    //        if let declarationEnd = xmlString.range(of:"?>")
    //        {
    //            let declaration = String(xmlString[..<declarationEnd.upperBound])
    //
    //            if (!declaration.contains(" encoding=") && 
    //                 declaration.contains("encoding="))
    //            {
    //                appLogMsg("\(sCurrMethodDisp) WARNING: XML declaration STILL missing space before encoding attribute after fix attempt...")
    //            }
    //            else if (declaration.contains(" encoding="))
    //            {
    //                appLogMsg("\(sCurrMethodDisp) Verified: XML declaration now properly formatted...")
    //            }
    //        }
    //    }
    //
    //    if (madeChanges)
    //    {
    //        appLogMsg("\(sCurrMethodDisp) XML pre-processing completed with modifications...")
    //    }
    //    else
    //    {
    //        appLogMsg("\(sCurrMethodDisp) XML pre-processing completed - no changes needed...")
    //    }
    //
    //    // Convert back to Data...
    //
    //    guard let processedData = xmlString.data(using:.utf8)
    //    else 
    //    {
    //        appLogMsg("\(sCurrMethodDisp) WARNING: Could not convert processed string back to data, returning original...")
    //
    //        return data
    //    }
    //
    //    return processedData
    //
    //}   // End of private func preprocessXMLData(_ data:Data)->Data.

    /// NSError code used when a SpreadsheetML file is cut off (callers treat it as a real error, not "not a spreadsheet").
    static let iTruncatedFileErrorCode:Int = 1004

    /// True when the data opens a <Workbook> but its tail has no closing </Workbook>.
    private static func isTruncatedWorkbook(_ data:Data)->Bool
    {

        guard data.count > 0
        else
        {
            return false
        }

        let sHead:String = String(decoding:data.prefix(8192), as:UTF8.self)

        guard sHead.contains("<Workbook")
        else
        {
            return false                // not a SpreadsheetML workbook at all - leave it to the normal paths...
        }

        let sTail:String = String(decoding:data.suffix(256), as:UTF8.self)

        return !sTail.contains("</Workbook>")

    }   // End of private static func isTruncatedWorkbook(_:).

    private func resetParserState() 
    {

        //  let sCurrMethod: String = #function
        //  let sCurrMethodDisp = "\(ClassInfo.sClsDisp)'\(sCurrMethod)':"
        let sCurrMethodDisp:String = #JmCurrentMethodInfo

        appLogMsg("\(sCurrMethodDisp) Resetting parser state")

        self.workbook            = nil
        self.currentWorksheet    = nil
        self.currentRow          = nil
        self.currentCell         = nil
        self.currentElementValue = ""
        
        self.currentRowIndex     = 0
        self.currentColumnIndex  = 0
        self.maxColumnIndex      = 0
        
        self.isInWorkbook        = false
        self.isInWorksheet       = false
        self.isInTable           = false
        self.isInRow             = false
        self.isInCell            = false
        self.isInData            = false
        
        self.parseError          = nil
        self.currentStyleID      = nil
        self.currentStyle        = nil
        self.currentColumnLayoutIndex = 0
        self.bFreezePanes        = false
        self.iSplitHorizontal    = 0
        self.iSplitVertical      = 0
        self.bInConditionalFormat = false
        self.currentCFFormat     = nil
        self.currentCFCondition  = nil
        self.sCFField            = nil
        self.sCFText             = ""

    }   // End of private func resetParserState().

    private func getAttributeValue(from attributeDict:[String:String],
                                   name:String,
                                   namespace:String = "urn:schemas-microsoft-com:office:spreadsheet")->String? 
    {

        // Try with ss: prefix...

        if let value = attributeDict["ss:\(name)"] 
        {
            return value
        }

        // Try without prefix...

        if let value = attributeDict[name] 
        {
            return value
        }

        return nil

    }   // End of private func getAttributeValue(from attributeDict:[String:String], name:String, namespace:String)->String? 

}   // End of class SpreadsheetXMLParser:NSObject.

// MARK: - XMLParserDelegate

extension SpreadsheetXMLParser:XMLParserDelegate 
{

    func parser(_ parser:XMLParser,
                didStartElement elementName:String,
                namespaceURI:String?,
                qualifiedName qName:String?,
                attributes attributeDict:[String:String] = [String:String]()) 
    {

        let sCurrMethod:String     = #function
        let sCurrMethodDisp:String = "\(ClassInfo.sClsDisp)'\(sCurrMethod)':"

        // Clear element value...

        currentElementValue = ""

        switch elementName 
        {
        case "Workbook":
            isInWorkbook = true

            appLogMsg("\(sCurrMethodDisp) Found <Workbook> element...")
        case "Worksheet":
            isInWorksheet    = true
            let sheetName    = getAttributeValue(from: attributeDict, name: "Name") ?? "Sheet\(workbook?.worksheets.count ?? 0 + 1)"
            currentWorksheet = SpreadsheetXMLWorksheet(name: sheetName)
            currentWorksheet?.isProtected = (getAttributeValue(from:attributeDict, name:"Protected") == "1")
            currentRowIndex  = 0
            maxColumnIndex   = 0

            appLogMsg("\(sCurrMethodDisp) Found <Worksheet> element: '\(sheetName)'...")
        case "Table":
            isInTable = true
            currentColumnLayoutIndex = 0

            if let sW = getAttributeValue(from:attributeDict, name:"DefaultColumnWidth"), let dW = Double(sW)
            {
                currentWorksheet?.defaultColumnWidth = dW
            }

            if let sH = getAttributeValue(from:attributeDict, name:"DefaultRowHeight"), let dH = Double(sH)
            {
                currentWorksheet?.defaultRowHeight = dH
            }
        case "Style":
            if let sID = getAttributeValue(from:attributeDict, name:"ID")
            {
                currentStyleID = sID
                currentStyle   = SpreadsheetXMLStyle()
            }
        case "Alignment":
            if currentStyle != nil
            {
                currentStyle?.horizontal = getAttributeValue(from:attributeDict, name:"Horizontal")
                currentStyle?.vertical   = getAttributeValue(from:attributeDict, name:"Vertical")
                currentStyle?.wrapText   = (getAttributeValue(from:attributeDict, name:"WrapText") == "1")
            }
        case "Border":
            if currentStyle != nil,
               let sPos = getAttributeValue(from:attributeDict, name:"Position"),
               getAttributeValue(from:attributeDict, name:"LineStyle") != nil
            {
                currentStyle?.borders[sPos] = (Int(getAttributeValue(from:attributeDict, name:"Weight") ?? "1") ?? 1)
            }
        case "Font":
            if currentStyle != nil
            {
                currentStyle?.fontName  = getAttributeValue(from:attributeDict, name:"FontName")
                currentStyle?.fontSize  = Double(getAttributeValue(from:attributeDict, name:"Size") ?? "")
                currentStyle?.fontColor = getAttributeValue(from:attributeDict, name:"Color")
                currentStyle?.bold      = (getAttributeValue(from:attributeDict, name:"Bold")      == "1")
                currentStyle?.italic    = (getAttributeValue(from:attributeDict, name:"Italic")    == "1")
                currentStyle?.underline = (getAttributeValue(from:attributeDict, name:"Underline") != nil)
            }
        case "Interior":
            if currentStyle != nil,
               let sColor = getAttributeValue(from:attributeDict, name:"Color"),
               (getAttributeValue(from:attributeDict, name:"Pattern") ?? "Solid") == "Solid"
            {
                currentStyle?.fillColor = sColor
            }
        case "NumberFormat":
            if currentStyle != nil
            {
                currentStyle?.numberFormat = getAttributeValue(from:attributeDict, name:"Format")
            }
        case "Protection":
            if currentStyle != nil, getAttributeValue(from:attributeDict, name:"Protected") == "0"
            {
                currentStyle?.isLocked = false
            }
        case "Column":
            if let sIdx = getAttributeValue(from:attributeDict, name:"Index"), let iIdx = Int(sIdx)
            {
                currentColumnLayoutIndex = (iIdx - 1)
            }

            let iSpan:Int = (Int(getAttributeValue(from:attributeDict, name:"Span") ?? "0") ?? 0)

            if let sW = getAttributeValue(from:attributeDict, name:"Width"), let dW = Double(sW)
            {
                for iOff in 0...iSpan
                {
                    currentWorksheet?.columnWidths[currentColumnLayoutIndex + iOff] = dW
                }
            }

            currentColumnLayoutIndex += (iSpan + 1)
        case "WorksheetOptions":
            bFreezePanes     = false
            iSplitHorizontal = 0
            iSplitVertical   = 0
        case "FreezePanes":
            bFreezePanes = true
        case "SplitHorizontal", "SplitVertical":
            currentElementValue = ""
            isInData            = true             // reuse the character collector for these 2 simple elements...

            appLogMsg("\(sCurrMethodDisp) Found <Table> element...")
        case "Row":
            isInRow            = true
            currentColumnIndex = 0

            // Check for row index override...

            if let indexStr = getAttributeValue(from:attributeDict, name:"Index"),
               let index    = Int(indexStr) 
            {
                currentRowIndex = (index - 1)           // Convert to 0-based...

                appLogMsg("\(sCurrMethodDisp) Found <Row> with explicit index: [\(index)]")
            }

            currentRow = SpreadsheetXMLRow(rowIndex:currentRowIndex)

            if let sRowStyle = getAttributeValue(from:attributeDict, name:"StyleID")
            {
                currentRow?.styleID = sRowStyle
            }

            // Check for row height...

            if let heightStr = getAttributeValue(from:attributeDict, name:"Height"),
               let height    = Double(heightStr) 
            {
                currentRow?.height = height
            }

            // Check for hidden...

            if let hiddenStr = getAttributeValue(from:attributeDict, name:"Hidden"),
               hiddenStr     == "1" 
            {
                currentRow?.isHidden = true
            }
        case "Cell":
            isInCell = true

            // Check for cell index override (for sparse columns)...

            if let indexStr = getAttributeValue(from: attributeDict, name: "Index"),
               let index = Int(indexStr) 
            {
                currentColumnIndex = (index - 1)        // Convert to 0-based

                appLogMsg("\(sCurrMethodDisp) Found <Cell> with explicit index: [\(index)]...")
            }

            currentCell = SpreadsheetXMLCell(columnIndex:currentColumnIndex)

            // Check for style...

            if let styleID = getAttributeValue(from:attributeDict, name:"StyleID") 
            {
                currentCell?.styleID = styleID
            }

            // Check for merge...

            if let mergeAcrossStr = getAttributeValue(from:attributeDict, name:"MergeAcross"),
               let mergeAcross    = Int(mergeAcrossStr) 
            {
                currentCell?.mergeAcross = mergeAcross
            }

            if let mergeDownStr = getAttributeValue(from:attributeDict, name:"MergeDown"),
               let mergeDown    = Int(mergeDownStr) 
            {
                currentCell?.mergeDown = mergeDown
            }

            // Check for formula...

            if let formula = getAttributeValue(from:attributeDict, name:"Formula") 
            {
                currentCell?.formula = formula
            }
        case "ConditionalFormatting":
            bInConditionalFormat = true
            currentCFFormat      = SpreadsheetXMLConditionalFormat()
            currentCFCondition   = nil
            sCFField             = nil
        case "Range" where bInConditionalFormat,
             "Value1" where bInConditionalFormat,
             "Value2" where bInConditionalFormat,
             "Qualifier" where bInConditionalFormat:
            sCFField = elementName
            sCFText  = ""
        case "Condition" where bInConditionalFormat:
            currentCFCondition = SpreadsheetXMLCondition()
        case "Format" where bInConditionalFormat:
            currentCFCondition?.formatStyle = (getAttributeValue(from:attributeDict, name:"Style") ?? "")
        case "Data":
            isInData = true
            currentCell?.hasData = true

            // Get data type...

            if let typeStr = getAttributeValue(from:attributeDict, name:"Type") 
            {
                currentCell?.type = SpreadsheetXMLDataType.fromString(typeStr)

                appLogMsg("\(sCurrMethodDisp) Found <Data> with type: [\(typeStr)]...")
            }
        default:
            break
        }

    }   // End of func parser(_ parser:XMLParser, didStartElement elementName:String, namespaceURI:String?, qualifiedName qName:String?, attributes attributeDict:[String:String]).

    func parser(_ parser:XMLParser, foundCharacters string:String) 
    {

        if isInData 
        {
            currentElementValue += string
        }

        if (sCFField != nil)
        {
            sCFText += string
        }

    }   // End of func parser(_ parser:XMLParser, foundCharacters string:String).

    func parser(_ parser:XMLParser, didEndElement elementName:String, namespaceURI:String?, qualifiedName qName:String?) 
    {

        let sCurrMethod:String     = #function
        let sCurrMethodDisp:String = "\(ClassInfo.sClsDisp)'\(sCurrMethod)':"

        switch elementName 
        {
        case "Workbook":
            isInWorkbook = false

            appLogMsg("\(sCurrMethodDisp) Closed </Workbook> element...")
        case "Style":
            if let sID = currentStyleID, let style = currentStyle
            {
                workbook?.styles[sID] = style
            }

            currentStyleID = nil
            currentStyle   = nil
        case "SplitHorizontal":
            isInData            = false
            iSplitHorizontal    = (Int(currentElementValue.trimmingCharacters(in:.whitespacesAndNewlines)) ?? 0)
            currentElementValue = ""
        case "SplitVertical":
            isInData            = false
            iSplitVertical      = (Int(currentElementValue.trimmingCharacters(in:.whitespacesAndNewlines)) ?? 0)
            currentElementValue = ""
        case "WorksheetOptions":
            if (bFreezePanes == true)
            {
                currentWorksheet?.freezeRows    = iSplitHorizontal
                currentWorksheet?.freezeColumns = iSplitVertical
            }
        case "Worksheet":
            isInWorksheet = false

            // Finalize worksheet...

            if var worksheet = currentWorksheet 
            {
                worksheet.rowCount    = (currentRowIndex + 1)
                worksheet.columnCount = (maxColumnIndex  + 1)

                workbook?.worksheets.append(worksheet)

                appLogMsg("\(sCurrMethodDisp) Closed </Worksheet>: '\(worksheet.name)' - [\(worksheet.rowCount)] rows, [\(worksheet.columnCount)] columns, [\(worksheet.totalCellCount)] cells...")
            }

            currentWorksheet = nil
        case "Table":
            isInTable = false

            appLogMsg("\(sCurrMethodDisp) Closed </Table> element...")
        case "Row":
            isInRow = false

            // Add row to worksheet...

            if let row = currentRow 
            {
                currentWorksheet?.rows.append(row)
            }

            currentRow       = nil
            currentRowIndex += 1
        case "Cell":
            isInCell = false

            // Add cell to row...

            if let cell = currentCell 
            {
                currentRow?.cells.append(cell)

                // Track max column index...

                if cell.columnIndex > maxColumnIndex 
                {
                    maxColumnIndex = cell.columnIndex
                }
            }

            currentCell         = nil
            currentColumnIndex += 1
        case "Range" where (sCFField == "Range"):
            // "R12C22" (one cell) or "R1C1:R3C4" - 1-based in the file, 0-based in the model...
            let listParts:[String] = sCFText.trimmingCharacters(in:.whitespacesAndNewlines).components(separatedBy:":")

            func parseRC(_ sRC:String)->(Int, Int)?
            {
                let sTrim:String = sRC.trimmingCharacters(in:.whitespaces)
                guard sTrim.hasPrefix("R"), let rangeC = sTrim.range(of:"C"),
                      let iRow = Int(sTrim[sTrim.index(after:sTrim.startIndex)..<rangeC.lowerBound]),
                      let iCol = Int(sTrim[rangeC.upperBound...])
                else
                {
                    return nil
                }

                return ((iRow - 1), (iCol - 1))
            }

            if let first = parseRC(listParts[0])
            {
                let last = ((listParts.count > 1) ? (parseRC(listParts[1]) ?? first) : first)

                currentCFFormat?.rowStart = first.0
                currentCFFormat?.colStart = first.1
                currentCFFormat?.rowEnd   = last.0
                currentCFFormat?.colEnd   = last.1
            }
            else
            {
                currentCFFormat = nil           // unusable range - drop this block
            }

            sCFField = nil
        case "Value1" where (sCFField == "Value1"):
            currentCFCondition?.formula  = sCFText.trimmingCharacters(in:.whitespacesAndNewlines)
            sCFField = nil
        case "Value2" where (sCFField == "Value2"):
            currentCFCondition?.formula2 = sCFText.trimmingCharacters(in:.whitespacesAndNewlines)
            sCFField = nil
        case "Qualifier" where (sCFField == "Qualifier"):
            currentCFCondition?.qualifier = sCFText.trimmingCharacters(in:.whitespacesAndNewlines)
            sCFField = nil
        case "Condition" where bInConditionalFormat:
            if let cond = currentCFCondition, (cond.formula.isEmpty == false)
            {
                currentCFFormat?.conditions.append(cond)
            }

            currentCFCondition = nil
        case "ConditionalFormatting":
            // Keep only blocks that actually carry a condition (the generator emits ~236,000 empty ones)...
            if let cf = currentCFFormat, (cf.conditions.isEmpty == false)
            {
                currentWorksheet?.conditionalFormats.append(cf)
            }

            bInConditionalFormat = false
            currentCFFormat      = nil
            currentCFCondition   = nil
            sCFField             = nil
        case "Data":
            isInData = false

            // Set cell value from accumulated text...

            if currentCell != nil 
            {
            //  currentCell?.value = currentElementValue.trimmingCharacters(in:.whitespacesAndNewlines)
                // <<CHICKEN-TRACKS>> (2026-10-05) Only newlines are trimmed now - Excel keeps a value's leading/trailing
                //                    SPACES (e.g. 'Eric Powell  Admin ') and so must a faithful .xlsx conversion...
                currentCell?.value = currentElementValue.trimmingCharacters(in:.newlines)

                appLogMsg("\(sCurrMethodDisp) Set cell value: [\(currentCell?.value ?? "")] (type: \(currentCell?.type.rawValue ?? "unknown"))...")
            }

            currentElementValue = ""
        default:
            break
        }

    }   // End of func parser(_ parser:XMLParser, didEndElement elementName:String, namespaceURI:String?, qualifiedName qName:String?).

    func parser(_ parser:XMLParser, parseErrorOccurred parseError:Error)
    {

        let sCurrMethod:String     = #function
        let sCurrMethodDisp:String = "\(ClassInfo.sClsDisp)'\(sCurrMethod)':"

        self.parseError = parseError

        appLogMsg("\(sCurrMethodDisp) ERROR: Parse error occurred: [\(parseError.localizedDescription)]...")

    }   // End of func parser(_ parser:sXMLParser, parseErrorOccurred parseError:Error).

    func parser(_ parser:XMLParser, validationErrorOccurred validationError:Error) 
    {

        let sCurrMethod:String     = #function
        let sCurrMethodDisp:String = "\(ClassInfo.sClsDisp)'\(sCurrMethod)':"

        appLogMsg("\(sCurrMethodDisp) WARNING: Validation error: [\(validationError.localizedDescription)]...")

    }   // End of func parser(_ parser:XMLParser, validationErrorOccurred validationError:Error).

}   // End of class SpreadsheetXMLParser:NSObject.


