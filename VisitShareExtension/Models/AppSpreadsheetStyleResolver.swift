//
//  AppSpreadsheetStyleResolver.swift
//  AnyPack
//
//  Created by Claude/Daryl Cox on 11/02/2026.
//  Copyright © JustMacApps 2023-2026. All rights reserved.
//

import JmEntityInfo
import Foundation

// <<CHICKEN-TRACKS>> (2026-11-02) Foundation-only helpers behind the grid's Excel-style formatting (fills, borders, fonts,
//                    alignment, number formats): which style applies to a cell, and how a number is shown under an Excel
//                    number-format code. Kept free of SwiftUI so it can be exercised outside the app.

@JmEntityInfo(vers:"v1.0201")
struct AppSpreadsheetStyleResolver
{

    /// The style a cell is drawn with: its own StyleID, else its row's StyleID (that is how Excel reads SpreadsheetML), else none.
    static func style(for cell:SpreadsheetXMLCell, row:SpreadsheetXMLRow, styles:[String:SpreadsheetXMLStyle])->SpreadsheetXMLStyle?
    {

        if let sID = (cell.styleID ?? row.styleID)
        {
            return styles[sID]
        }

        return nil

    }   // End of static func style(for:row:styles:).

    /// Shows `sValue` the way Excel would under the number-format code `sFormat` (e.g. `"$"#,##0.00` -> $12.50).
    /// Returns nil when there is nothing to apply - General, no format, a date/time/text format, or a value that isn't a number -
    /// so the caller keeps its normal display.
    static func formattedNumber(_ sValue:String, format sFormat:String?)->String?
    {

        guard let sFormatRaw = sFormat?.trimmingCharacters(in:.whitespaces), !sFormatRaw.isEmpty,
              sFormatRaw.lowercased() != "general",
              let dValue = Double(sValue.trimmingCharacters(in:.whitespaces)), dValue.isFinite
        else
        {
            return nil
        }

        // First section only (positive numbers); literal text in quotes / after a backslash is kept as is...

        let sSection:String = (sFormatRaw.components(separatedBy:";").first ?? sFormatRaw)

        var sPrefix:String      = ""
        var sSuffix:String      = ""
        var sPattern:String     = ""
        var bInQuote:Bool       = false
        var bEscape:Bool        = false
        var bSeenDigits:Bool    = false
        var bAfterDigits:Bool   = false

        for ch in sSection
        {
            if (bEscape)
            {
                if (bAfterDigits) { sSuffix.append(ch) } else { sPrefix.append(ch) }
                bEscape = false
                continue
            }

            if (ch == "\\")
            {
                bEscape = true
                continue
            }

            if (ch == "\"")
            {
                bInQuote.toggle()
                continue
            }

            if (bInQuote)
            {
                if (bAfterDigits) { sSuffix.append(ch) } else { sPrefix.append(ch) }
                continue
            }

            if ("0#?,.".contains(ch))
            {
                if (bAfterDigits) { return nil }        // digit placeholders split by text - not a format we draw

                sPattern.append(ch)
                bSeenDigits = true
            }
            else if (ch == "%")
            {
                sSuffix.append(ch)
                bAfterDigits = bSeenDigits
            }
            else if (ch == "$" || ch == " " || ch == "-" || ch == "(" || ch == ")")
            {
                if (bSeenDigits) { bAfterDigits = true; sSuffix.append(ch) } else { sPrefix.append(ch) }
            }
            else if (ch == "_" || ch == "*")
            {
                continue                                // padding directives - ignored
            }
            else
            {
                return nil                              // d/m/y/h/s/E/@ and friends: dates, text, scientific - leave to the caller
            }
        }

        guard bSeenDigits
        else
        {
            return nil
        }

        let bPercent:Bool   = sSuffix.contains("%")
        let bGrouping:Bool  = sPattern.contains(",")
        let listParts:[Substring] = sPattern.split(separator:".", maxSplits:1, omittingEmptySubsequences:false)
        let sFraction:String = (listParts.count > 1 ? String(listParts[1]) : "")
        let iMinFraction:Int = sFraction.filter { $0 == "0" }.count
        let iMaxFraction:Int = sFraction.filter { $0 == "0" || $0 == "#" }.count

        let formatter:NumberFormatter = NumberFormatter()

        formatter.locale                = Locale(identifier:"en_US_POSIX")
        formatter.numberStyle           = .decimal
        formatter.usesGroupingSeparator = bGrouping
        formatter.groupingSeparator     = ","
        formatter.decimalSeparator      = "."
        formatter.minimumFractionDigits = iMinFraction
        formatter.maximumFractionDigits = iMaxFraction
        formatter.minimumIntegerDigits  = 1
        formatter.roundingMode          = .halfUp

        let dScaled:Double = (bPercent ? (abs(dValue) * 100) : abs(dValue))

        guard let sNumber = formatter.string(from:NSNumber(value:dScaled))
        else
        {
            return nil
        }

        return ((dValue < 0 && dScaled != 0) ? "-" : "") + sPrefix + sNumber + sSuffix

    }   // End of static func formattedNumber(_:format:).

}   // End of struct AppSpreadsheetStyleResolver.

// MARK: - Conditional formatting (Excel's red "has text" highlight)

/// What a conditional-formatting rule paints on a cell: a fill and/or a font color ("#RRGGBB").
struct AppConditionalLook
{
    var sFill:String? = nil
    var sFont:String? = nil
}

/// Works out, once per worksheet, which cells a conditional-formatting rule currently lights up (the BigTest report's
/// LEN(TRIM(cell)) rules: "this cell has text"), by running each rule through the formula engine. Held by the screen as plain
/// state so the (cheap) lookups survive re-renders; a different workbook/worksheet recomputes.
@JmEntityInfo(vers:"v1.0101")
final class AppConditionalFormatCache
{

    private var idWorkbook:UUID?                              = nil
    private var engine:AppXlsxFormulaEngine?                  = nil
    private var dictLooks:[UUID:[UInt64:AppConditionalLook]]  = [UUID:[UInt64:AppConditionalLook]]()

    static func key(row iRow:Int, col iCol:Int)->UInt64
    {
        return (UInt64(iRow) << 20) | UInt64(iCol)
    }

    /// "color:#9C0006;background:#FFC7CE" -> look
    private static func look(from sStyle:String)->AppConditionalLook
    {

        var look:AppConditionalLook = AppConditionalLook()

        for sPart in sStyle.split(separator:";")
        {
            let listKV:[Substring] = sPart.split(separator:":", maxSplits:1)

            guard listKV.count == 2
            else
            {
                continue
            }

            let sKey:String = listKV[0].trimmingCharacters(in:.whitespaces).lowercased()
            let sVal:String = listKV[1].trimmingCharacters(in:.whitespaces)

            if (sKey == "color")                                  { look.sFont = sVal }
            else if (sKey == "background" || sKey == "background-color") { look.sFill = sVal }
        }

        return look

    }

    private static func isTrue(_ v:AppXlsxValue)->Bool
    {

        switch v
        {
        case .number(let d):
            return (d != 0)
        case .bool(let b):
            return b
        default:
            return false
        }

    }

    /// The lit-up cells of worksheet iSheet, keyed by key(row:col:) (0-based).
    func looks(for workbook:SpreadsheetXMLWorkbook, sheetIndex iSheet:Int)->[UInt64:AppConditionalLook]
    {

        guard iSheet >= 0, iSheet < workbook.worksheets.count
        else
        {
            return [:]
        }

        let worksheet:SpreadsheetXMLWorksheet = workbook.worksheets[iSheet]

        guard !worksheet.conditionalFormats.isEmpty
        else
        {
            return [:]
        }

        if (idWorkbook != workbook.id)
        {
            idWorkbook = workbook.id
            engine     = nil
            dictLooks  = [UUID:[UInt64:AppConditionalLook]]()
        }

        if let cached = dictLooks[worksheet.id]
        {
            return cached
        }

        if (engine == nil)
        {
            engine = AppXlsxFormulaEngine(workbook:workbook)
        }

        var dictResult:[UInt64:AppConditionalLook] = [UInt64:AppConditionalLook]()
        var cEvaluated:Int                         = 0

        for cf in worksheet.conditionalFormats
        {
            guard cf.rowEnd >= cf.rowStart, cf.colEnd >= cf.colStart
            else
            {
                continue
            }

            for iRow in cf.rowStart...cf.rowEnd
            {
                for iCol in cf.colStart...cf.colEnd
                {
                    cEvaluated += 1

                    if (cEvaluated > 200_000) { break }                       // a runaway range - stop rather than hang the screen

                    let k:UInt64 = AppConditionalFormatCache.key(row:iRow, col:iCol)

                    if (dictResult[k] != nil) { continue }                    // higher-priority rule already painted it

                    for cond in cf.conditions where cond.qualifier == nil
                    {
                        if let e = engine, AppConditionalFormatCache.isTrue(e.evaluateFormula(cond.formula, sheet:iSheet, row:iRow, col:iCol))
                        {
                            dictResult[k] = AppConditionalFormatCache.look(from:cond.formatStyle)
                            break
                        }
                    }
                }
            }
        }

        dictLooks[worksheet.id] = dictResult

        return dictResult

    }   // End of func looks(for:sheetIndex:).

}   // End of final class AppConditionalFormatCache.
