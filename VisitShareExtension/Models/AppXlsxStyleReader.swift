//
//  AppXlsxStyleReader.swift
//  AnyPack
//
//  Created by Claude/Daryl Cox on 11/02/2026.
//  Copyright © JustMacApps 2023-2026. All rights reserved.
//

import JmEntityInfo
import Foundation
import Compression

// <<CHICKEN-TRACKS>> (2026-11-02) Reads an .xlsx's STYLES (fills, borders, fonts, alignment, number formats) and its CONDITIONAL
// FORMATTING so the grid can be drawn the way Excel shows the file.
//
// WHY NOT CoreXLSX's parseStyles(): it throws on any workbook whose <dxfs> (the conditional-formatting styles) is non-empty - its
// <dxf> decoder insists on a numFmtId a dxf never has - and the BigTest report written by AppXlsxWriter has exactly that. So the
// whole styles part is read here with the Foundation XMLParser (plus a tiny read-only ZIP reader), which never throws on a
// well-formed styles.xml and ignores what it doesn't know.

@JmEntityInfo(vers:"v1.0103")
struct AppXlsxStyleReader
{

    /// Everything the grid needs from the package: the styles by cell-format index, and the dxf look strings by dxfId.
    struct Result
    {
        var listStyles:[SpreadsheetXMLStyle] = [SpreadsheetXMLStyle]()      // index = the cell's s="n" (cellXfs index)
        var listDxfs:[String]                = [String]()                   // index = dxfId -> "color:#RRGGBB;background:#RRGGBB"
    }

    // MARK: - Public

    /// Opens the package once; nil when it can't be read as a zip (the caller then just shows values).
    static func open(url:URL)->AppXlsxZip?
    {
        return AppXlsxZip(url:url)
    }

    static func readStyles(zip:AppXlsxZip)->Result
    {

        guard let data = zip.contents(of:"xl/styles.xml")
        else
        {
            return Result()
        }

        let handler:StylesParser = StylesParser()
        let parser:XMLParser     = XMLParser(data:data)

        parser.delegate = handler
        parser.parse()

        var result:Result = Result()

        result.listDxfs = handler.listDxfs

        for xf in handler.listXfs
        {
            var style:SpreadsheetXMLStyle = SpreadsheetXMLStyle()

            if (xf.iFont >= 0 && xf.iFont < handler.listFonts.count)
            {
                let f:FontRec = handler.listFonts[xf.iFont]

                style.fontName  = f.sName
                style.fontSize  = f.dSize
                style.fontColor = f.sColor
                style.bold      = f.bBold
                style.italic    = f.bItalic
            }

            if (xf.iFill >= 0 && xf.iFill < handler.listFills.count)
            {
                style.fillColor = handler.listFills[xf.iFill]
            }

            if (xf.iBorder >= 0 && xf.iBorder < handler.listBorders.count)
            {
                style.borders = handler.listBorders[xf.iBorder]
            }

            style.horizontal = xf.sHorizontal
            style.vertical   = xf.sVertical
            style.wrapText   = xf.bWrap

            if let sCustom = handler.dictNumFmts[xf.iNumFmt]
            {
                style.numberFormat = sCustom
            }
            else
            {
                switch xf.iNumFmt
                {
                case 1:  style.numberFormat = "0"
                case 2:  style.numberFormat = "0.00"
                case 3:  style.numberFormat = "#,##0"
                case 4:  style.numberFormat = "#,##0.00"
                case 9:  style.numberFormat = "0%"
                case 10: style.numberFormat = "0.00%"
                default: break
                }
            }

            result.listStyles.append(style)
        }

        return result

    }   // End of static func readStyles(zip:).

    /// The <conditionalFormatting> 'expression' rules of one worksheet part, as the app's model (formula converted A1 -> R1C1 relative
    /// to each range's first cell, so one evaluator serves both the XML (.xls) and the .xlsx sources).
    static func readConditionalFormats(zip:AppXlsxZip, sheetPath sPath:String, dxfs listDxfs:[String])->[SpreadsheetXMLConditionalFormat]
    {

        let sPart:String = (sPath.hasPrefix("/") ? String(sPath.dropFirst()) : (sPath.hasPrefix("xl/") ? sPath : "xl/" + sPath))

        guard let data = zip.contents(of:sPart)
        else
        {
            return []
        }

        // Cheap pre-check: most sheets have none, and a worksheet part can be large...

        guard data.range(of:Data("conditionalFormatting".utf8)) != nil
        else
        {
            return []
        }

        let handler:ConditionalParser = ConditionalParser(dxfs:listDxfs)
        let parser:XMLParser          = XMLParser(data:data)

        parser.delegate = handler
        parser.parse()

        return handler.listFormats

    }   // End of static func readConditionalFormats(zip:sheetPath:dxfs:).

    // MARK: - Colors

    /// Excel's legacy indexed palette - the entries Excel actually writes today (0-31).
    private static let listIndexedColors:[String] = [
        "000000", "FFFFFF", "FF0000", "00FF00", "0000FF", "FFFF00", "FF00FF", "00FFFF",
        "000000", "FFFFFF", "FF0000", "00FF00", "0000FF", "FFFF00", "FF00FF", "00FFFF",
        "800000", "008000", "000080", "808000", "800080", "008080", "C0C0C0", "808080",
        "9999FF", "993366", "FFFFCC", "CCFFFF", "660066", "FF8080", "0066CC", "CCCCFF"]

    /// <color rgb= indexed= theme=> attributes -> "#RRGGBB" (nil for automatic / unknown colors).
    fileprivate static func hex(_ attrs:[String:String])->String?
    {

        if let sRgb = attrs["rgb"]
        {
            if (sRgb.count == 8) { return "#" + String(sRgb.suffix(6)).uppercased() }
            if (sRgb.count == 6) { return "#" + sRgb.uppercased() }
        }

        if let sIndexed = attrs["indexed"], let i = Int(sIndexed), i >= 0, i < listIndexedColors.count
        {
            return "#" + listIndexedColors[i]
        }

        if let sTheme = attrs["theme"], let i = Int(sTheme)
        {
            if (i == 0) { return "#FFFFFF" }            // theme 0/1 = the light/dark text-background pair (tints are not applied)
            if (i == 1) { return "#000000" }
        }

        return nil

    }   // End of fileprivate static func hex(_:).

    // MARK: - styles.xml

    fileprivate struct FontRec
    {
        var sName:String?   = nil
        var dSize:Double?   = nil
        var sColor:String?  = nil
        var bBold:Bool      = false
        var bItalic:Bool    = false
    }

    fileprivate struct XfRec
    {
        var iNumFmt:Int         = 0
        var iFont:Int           = 0
        var iFill:Int           = 0
        var iBorder:Int         = 0
        var sHorizontal:String? = nil
        var sVertical:String?   = nil
        var bWrap:Bool          = false
    }

    private final class StylesParser:NSObject, XMLParserDelegate
    {

        var dictNumFmts:[Int:String]             = [Int:String]()
        var listFonts:[FontRec]                  = [FontRec]()
        var listFills:[String?]                  = [String?]()           // "#RRGGBB" for a solid fill, else nil
        var listBorders:[[String:Int]]           = [[String:Int]]()
        var listXfs:[XfRec]                      = [XfRec]()
        var listDxfs:[String]                    = [String]()

        private var sSection:String              = ""
        private var curFont:FontRec?             = nil
        private var sFillType:String             = ""
        private var sFillFg:String?              = nil
        private var curBorder:[String:Int]?      = nil
        private var curXf:XfRec?                 = nil
        private var sDxfFont:String?             = nil
        private var sDxfFill:String?             = nil
        private var sDxfPart:String              = ""                    // "font" / "fill" while inside a dxf

        private static func capitalized(_ s:String)->String
        {
            return (s.prefix(1).uppercased() + s.dropFirst())
        }

        func parser(_ parser:XMLParser, didStartElement elementName:String, namespaceURI:String?, qualifiedName qName:String?, attributes a:[String:String])
        {

            switch elementName
            {
            case "numFmts", "fonts", "fills", "borders", "cellStyleXfs", "cellXfs", "dxfs":
                sSection = elementName
            case "numFmt":
                if (sSection == "numFmts"), let sId = a["numFmtId"], let i = Int(sId), let sCode = a["formatCode"]
                {
                    dictNumFmts[i] = sCode
                }
            case "font":
                if (sSection == "fonts")      { curFont = FontRec() }
                else if (sSection == "dxfs")  { sDxfPart = "font" }
            case "b":
                if (sSection == "fonts") { curFont?.bBold = !(a["val"] == "0" || a["val"] == "false") }
            case "i":
                if (sSection == "fonts") { curFont?.bItalic = !(a["val"] == "0" || a["val"] == "false") }
            case "sz":
                if (sSection == "fonts") { curFont?.dSize = Double(a["val"] ?? "") }
            case "name":
                if (sSection == "fonts") { curFont?.sName = a["val"] }
            case "color":
                if (sSection == "fonts")                         { curFont?.sColor = AppXlsxStyleReader.hex(a) }
                else if (sSection == "dxfs" && sDxfPart == "font") { sDxfFont = AppXlsxStyleReader.hex(a) }
            case "fill":
                if (sSection == "fills")      { sFillType = ""; sFillFg = nil }
                else if (sSection == "dxfs")  { sDxfPart = "fill" }
            case "patternFill":
                if (sSection == "fills") { sFillType = (a["patternType"] ?? "") }
            case "fgColor":
                if (sSection == "fills") { sFillFg = AppXlsxStyleReader.hex(a) }
                else if (sSection == "dxfs" && sDxfPart == "fill" && sDxfFill == nil) { sDxfFill = AppXlsxStyleReader.hex(a) }
            case "bgColor":
                if (sSection == "dxfs" && sDxfPart == "fill") { sDxfFill = (AppXlsxStyleReader.hex(a) ?? sDxfFill) }     // a dxf's solid fill color lives in bgColor
            case "border":
                if (sSection == "borders") { curBorder = [String:Int]() }
            case "left", "right", "top", "bottom":
                if (sSection == "borders"), let sStyle = a["style"], sStyle != "none"
                {
                    let iWeight:Int = ((sStyle == "medium") ? 2 : ((sStyle == "thick" || sStyle == "double") ? 3 : 1))

                    curBorder?[StylesParser.capitalized(elementName)] = iWeight
                }
            case "xf":
                if (sSection == "cellXfs")
                {
                    var xf:XfRec = XfRec()

                    xf.iNumFmt = (Int(a["numFmtId"] ?? "") ?? 0)
                    xf.iFont   = (Int(a["fontId"]   ?? "") ?? 0)
                    xf.iFill   = (Int(a["fillId"]   ?? "") ?? 0)
                    xf.iBorder = (Int(a["borderId"] ?? "") ?? 0)

                    curXf = xf
                }
            case "alignment":
                if (sSection == "cellXfs")
                {
                    curXf?.sHorizontal = a["horizontal"].map { StylesParser.capitalized($0) }
                    curXf?.sVertical   = a["vertical"].map   { StylesParser.capitalized($0) }
                    curXf?.bWrap       = (a["wrapText"] == "1" || a["wrapText"] == "true")
                }
            case "dxf":
                if (sSection == "dxfs") { sDxfFont = nil; sDxfFill = nil; sDxfPart = "" }
            default:
                break
            }

        }

        func parser(_ parser:XMLParser, didEndElement elementName:String, namespaceURI:String?, qualifiedName qName:String?)
        {

            switch elementName
            {
            case "numFmts", "fonts", "fills", "borders", "cellStyleXfs", "cellXfs", "dxfs":
                sSection = ""
            case "font":
                if (sSection == "fonts"), let f = curFont { listFonts.append(f); curFont = nil }
                else if (sSection == "dxfs") { sDxfPart = "" }
            case "fill":
                if (sSection == "fills") { listFills.append(sFillType == "solid" ? sFillFg : nil) }
                else if (sSection == "dxfs") { sDxfPart = "" }
            case "border":
                if (sSection == "borders"), let b = curBorder { listBorders.append(b); curBorder = nil }
            case "xf":
                if (sSection == "cellXfs"), let xf = curXf { listXfs.append(xf); curXf = nil }
            case "dxf":
                if (sSection == "dxfs")
                {
                    var listParts:[String] = [String]()

                    if let c = sDxfFont { listParts.append("color:\(c)") }
                    if let c = sDxfFill { listParts.append("background:\(c)") }

                    listDxfs.append(listParts.joined(separator:";"))
                }
            default:
                break
            }

        }

    }   // End of private final class StylesParser.

    // MARK: - worksheet <conditionalFormatting>

    private final class ConditionalParser:NSObject, XMLParserDelegate
    {

        let listDxfs:[String]
        var listFormats:[SpreadsheetXMLConditionalFormat]   = [SpreadsheetXMLConditionalFormat]()

        private var listRanges:[(r1:Int, c1:Int, r2:Int, c2:Int)] = []
        private var listRules:[(sFormula:String, iDxf:Int)]      = []
        private var curDxf:Int                                   = -1
        private var bExpression:Bool                             = false
        private var bInFormula:Bool                              = false
        private var sFormula:String                              = ""

        init(dxfs listDxfs:[String])
        {
            self.listDxfs = listDxfs
        }

        /// "V12" / "$A$1:B3" -> 0-based (row1, col1, row2, col2)
        private static func parseRange(_ s:String)->(r1:Int, c1:Int, r2:Int, c2:Int)?
        {

            func cell(_ t:Substring)->(row:Int, col:Int)?
            {
                var iCol:Int = 0
                var iRow:Int = 0

                for u in t.unicodeScalars
                {
                    if (u.value >= 65 && u.value <= 90)       { iCol = (iCol * 26) + Int(u.value - 64) }
                    else if (u.value >= 97 && u.value <= 122) { iCol = (iCol * 26) + Int(u.value - 96) }
                    else if (u.value >= 48 && u.value <= 57)  { iRow = (iRow * 10) + Int(u.value - 48) }
                }

                return ((iRow > 0 && iCol > 0) ? (row:iRow - 1, col:iCol - 1) : nil)
            }

            let listParts:[Substring] = s.split(separator:":")

            guard let first = listParts.first, let a = cell(first)
            else
            {
                return nil
            }

            let b = ((listParts.count > 1) ? (cell(listParts[1]) ?? a) : a)

            return (r1:min(a.row, b.row), c1:min(a.col, b.col), r2:max(a.row, b.row), c2:max(a.col, b.col))

        }

        func parser(_ parser:XMLParser, didStartElement elementName:String, namespaceURI:String?, qualifiedName qName:String?, attributes a:[String:String])
        {

            switch elementName
            {
            case "conditionalFormatting":
                listRanges = (a["sqref"] ?? "").split(separator:" ").compactMap { ConditionalParser.parseRange(String($0)) }
                listRules  = []
            case "cfRule":
                bExpression = (a["type"] == "expression")
                curDxf      = (Int(a["dxfId"] ?? "") ?? -1)
                sFormula    = ""
            case "formula":
                bInFormula = true
                sFormula   = ""
            default:
                break
            }

        }

        func parser(_ parser:XMLParser, foundCharacters string:String)
        {
            if (bInFormula) { sFormula += string }
        }

        func parser(_ parser:XMLParser, didEndElement elementName:String, namespaceURI:String?, qualifiedName qName:String?)
        {

            switch elementName
            {
            case "formula":
                bInFormula = false
            case "cfRule":
                if (bExpression && !sFormula.isEmpty)
                {
                    listRules.append((sFormula:sFormula, iDxf:curDxf))
                }
            case "conditionalFormatting":
                // <<CHICKEN-TRACKS>> (2026-11-02) ONE formula serves every area of a multi-area sqref ("V12 V19 P20:P22 ..."), and its relative references
                //                    are anchored at the top-left of the BOUNDING BOX of all the areas (smallest row, smallest column) - confirmed on
                //                    Excel's own copy of the BigTest report, where "LEN(TRIM(P12))" over that sqref means "this cell has text".
                let iAnchorRow:Int = (listRanges.map { $0.r1 }.min() ?? 0)
                let iAnchorCol:Int = (listRanges.map { $0.c1 }.min() ?? 0)

                for range in listRanges
                {
                    var cf:SpreadsheetXMLConditionalFormat = SpreadsheetXMLConditionalFormat()

                    cf.rowStart = range.r1
                    cf.colStart = range.c1
                    cf.rowEnd   = range.r2
                    cf.colEnd   = range.c2

                    for rule in listRules
                    {
                        var cond:SpreadsheetXMLCondition = SpreadsheetXMLCondition()

                        cond.formula     = AppXlsxStyleReader.a1ToR1C1(rule.sFormula, anchorRow:iAnchorRow, anchorCol:iAnchorCol)
                        cond.formatStyle = ((rule.iDxf >= 0 && rule.iDxf < listDxfs.count) ? listDxfs[rule.iDxf] : "")

                        cf.conditions.append(cond)
                    }

                    if (!cf.conditions.isEmpty)
                    {
                        listFormats.append(cf)
                    }
                }
            default:
                break
            }

        }

    }   // End of private final class ConditionalParser.

    // MARK: - A1 -> R1C1

    /// "LEN(TRIM(V12))" with anchor (row 11, col 21) -> "LEN(TRIM(RC))" - references become relative to the anchor cell.
    static func a1ToR1C1(_ sFormula:String, anchorRow iAnchorRow:Int, anchorCol iAnchorCol:Int)->String
    {

        let chars:[Character] = Array(sFormula)
        var out:String        = String()
        var i:Int             = 0

        func isIdent(_ c:Character)->Bool
        {
            return (c.isLetter || c.isNumber || c == "_" || c == ".")
        }

        while (i < chars.count)
        {
            let c:Character = chars[i]

            // Quoted text / sheet names are copied verbatim...

            if (c == "\"" || c == "'")
            {
                let q:Character = c

                out.append(c)
                i += 1

                while (i < chars.count)
                {
                    out.append(chars[i])

                    if (chars[i] == q)
                    {
                        if (i + 1 < chars.count && chars[i + 1] == q)
                        {
                            out.append(q)
                            i += 2
                            continue
                        }

                        i += 1
                        break
                    }

                    i += 1
                }

                continue
            }

            // A cell reference: [$]LETTERS[$]DIGITS, at a token start, not followed by more identifier characters or "("...

            if ((c == "$" || (c.isLetter && c.isASCII)) && (i == 0 || !isIdent(chars[i - 1])))
            {
                var j:Int             = i
                var bAbsCol:Bool      = false
                var bAbsRow:Bool      = false
                var sLetters:String   = ""
                var sDigits:String    = ""

                if (chars[j] == "$") { bAbsCol = true; j += 1 }

                while (j < chars.count && chars[j].isLetter && chars[j].isASCII) { sLetters.append(chars[j]); j += 1 }

                if (j < chars.count && chars[j] == "$") { bAbsRow = true; j += 1 }

                while (j < chars.count && chars[j].isNumber && chars[j].isASCII) { sDigits.append(chars[j]); j += 1 }

                let bFollowedByIdent:Bool = (j < chars.count && (isIdent(chars[j]) || chars[j] == "("))

                if !sLetters.isEmpty && sLetters.count <= 3 && !sDigits.isEmpty && !bFollowedByIdent, let iRow = Int(sDigits)
                {
                    var iCol:Int = 0

                    for u in sLetters.uppercased().unicodeScalars { iCol = (iCol * 26) + Int(u.value - 64) }

                    let sRowPart:String = (bAbsRow ? "R\(iRow)" : ((iRow - 1 - iAnchorRow) == 0 ? "R" : "R[\(iRow - 1 - iAnchorRow)]"))
                    let sColPart:String = (bAbsCol ? "C\(iCol)" : ((iCol - 1 - iAnchorCol) == 0 ? "C" : "C[\(iCol - 1 - iAnchorCol)]"))

                    out += sRowPart + sColPart
                    i = j
                    continue
                }
            }

            out.append(c)
            i += 1
        }

        return out

    }   // End of static func a1ToR1C1(_:anchorRow:anchorCol:).

}   // End of struct AppXlsxStyleReader.

// MARK: - Minimal read-only ZIP (central directory + raw DEFLATE via the Compression framework)

@JmEntityInfo(vers:"v1.0101")
final class AppXlsxZip
{

    private struct Entry
    {
        let iMethod:UInt16
        let iCompressedSize:Int
        let iSize:Int
        let iLocalOffset:Int
    }

    private let data:Data
    private var entries:[String:Entry] = [String:Entry]()

    private static func u16(_ d:Data, _ i:Int)->Int
    {
        return Int(d[d.startIndex + i]) | (Int(d[d.startIndex + i + 1]) << 8)
    }

    private static func u32(_ d:Data, _ i:Int)->Int
    {
        return u16(d, i) | (u16(d, i + 2) << 16)
    }

    init?(url:URL)
    {

        guard let data = try? Data(contentsOf:url, options:.mappedIfSafe), data.count >= 22
        else
        {
            return nil
        }

        self.data = data

        var iEocd:Int = -1
        var i:Int     = (data.count - 22)
        let iStop:Int = max(0, data.count - 22 - 65535)

        while (i >= iStop)
        {
            if (AppXlsxZip.u32(data, i) == 0x06054B50) { iEocd = i; break }

            i -= 1
        }

        guard iEocd >= 0
        else
        {
            return nil
        }

        let cEntries:Int  = AppXlsxZip.u16(data, iEocd + 10)
        var iCdOffset:Int = AppXlsxZip.u32(data, iEocd + 16)

        guard iCdOffset != 0xFFFFFFFF, cEntries != 0xFFFF
        else
        {
            return nil                                  // ZIP64 - not supported here
        }

        for _ in 0..<cEntries
        {
            guard iCdOffset + 46 <= data.count, AppXlsxZip.u32(data, iCdOffset) == 0x02014B50
            else
            {
                return nil
            }

            let iMethod:UInt16  = UInt16(AppXlsxZip.u16(data, iCdOffset + 10))
            let iComp:Int       = AppXlsxZip.u32(data, iCdOffset + 20)
            let iSize:Int       = AppXlsxZip.u32(data, iCdOffset + 24)
            let iNameLen:Int    = AppXlsxZip.u16(data, iCdOffset + 28)
            let iExtraLen:Int   = AppXlsxZip.u16(data, iCdOffset + 30)
            let iCommentLen:Int = AppXlsxZip.u16(data, iCdOffset + 32)
            let iLocal:Int      = AppXlsxZip.u32(data, iCdOffset + 42)

            let nameData:Data   = data.subdata(in:(data.startIndex + iCdOffset + 46)..<(data.startIndex + iCdOffset + 46 + iNameLen))

            entries[String(data:nameData, encoding:.utf8) ?? ""] = Entry(iMethod:iMethod, iCompressedSize:iComp, iSize:iSize, iLocalOffset:iLocal)

            iCdOffset += (46 + iNameLen + iExtraLen + iCommentLen)
        }

    }

    /// The uncompressed bytes of one part, or nil when it is missing or can't be unpacked.
    func contents(of sName:String)->Data?
    {

        guard let entry = entries[sName]
        else
        {
            return nil
        }

        let iHeader:Int = entry.iLocalOffset

        guard iHeader + 30 <= data.count, AppXlsxZip.u32(data, iHeader) == 0x04034B50
        else
        {
            return nil
        }

        let iStart:Int = (iHeader + 30 + AppXlsxZip.u16(data, iHeader + 26) + AppXlsxZip.u16(data, iHeader + 28))

        guard iStart + entry.iCompressedSize <= data.count
        else
        {
            return nil
        }

        let slice:Data = data.subdata(in:(data.startIndex + iStart)..<(data.startIndex + iStart + entry.iCompressedSize))

        if (entry.iMethod == 0)
        {
            return slice
        }

        guard entry.iMethod == 8
        else
        {
            return nil
        }

        if (entry.iSize == 0)
        {
            return Data()
        }

        let dst:UnsafeMutablePointer<UInt8> = UnsafeMutablePointer<UInt8>.allocate(capacity:entry.iSize)

        defer { dst.deallocate() }

        let iOut:Int = slice.withUnsafeBytes
        { (raw:UnsafeRawBufferPointer) -> Int in
            guard let base = raw.bindMemory(to:UInt8.self).baseAddress
            else
            {
                return 0
            }

            return compression_decode_buffer(dst, entry.iSize, base, slice.count, nil, COMPRESSION_ZLIB)
        }

        return ((iOut == entry.iSize) ? Data(bytes:dst, count:iOut) : nil)

    }   // End of func contents(of:).

}   // End of final class AppXlsxZip.
