//! Helpers for writing CSV data (RFC 4180).
//!
//! Fields containing a comma, double quote, CR or LF are wrapped in double
//! quotes, and any double quote inside them is doubled. Rows end with CRLF.

const std = @import("std");
const Writer = std.Io.Writer;

/// Returns true if `field` must be wrapped in quotes to be valid CSV.
fn needsQuotes(field: []const u8) bool {
    for (field) |c| {
        if (c == ',' or c == '"' or c == '\n' or c == '\r') return true;
    }
    return false;
}

/// Writes one field, quoting and escaping it only if needed.
/// Does not write a separator or line ending.
pub fn writeField(w: *Writer, field: []const u8) Writer.Error!void {
    if (!needsQuotes(field)) return w.writeAll(field);

    try w.writeByte('"');
    for (field) |c| {
        if (c == '"') try w.writeByte('"'); // double the quote
        try w.writeByte(c);
    }
    try w.writeByte('"');
}

/// Writes `fields` separated by commas, followed by `\r\n`.
///
/// A row with exactly one empty field is written as `""` so it is not
/// mistaken for a blank line. An empty `fields` slice writes a blank line.
pub fn writeRow(w: *Writer, fields: []const []const u8) Writer.Error!void {
    if (fields.len == 1 and fields[0].len == 0) {
        try w.writeAll("\"\"");
    } else {
        for (fields, 0..) |f, i| {
            if (i != 0) try w.writeByte(',');
            try writeField(w, f);
        }
    }
    try w.writeAll("\r\n");
}

test "csv escaping" {
    var buf: [128]u8 = undefined;
    var w: Writer = .fixed(&buf);
    try writeRow(&w, &.{ "name", "say \"hi\"", "a,b" });
    try std.testing.expectEqualStrings("name,\"say \"\"hi\"\"\",\"a,b\"\r\n", w.buffered());
}

test "newline in field is quoted" {
    var buf: [64]u8 = undefined;
    var w: Writer = .fixed(&buf);
    try writeRow(&w, &.{ "a\nb", "c" });
    try std.testing.expectEqualStrings("\"a\nb\",c\r\n", w.buffered());
}

test "carriage return in field is quoted" {
    var buf: [64]u8 = undefined;
    var w: Writer = .fixed(&buf);
    try writeRow(&w, &.{"a\rb"});
    try std.testing.expectEqualStrings("\"a\rb\"\r\n", w.buffered());
}

test "empty field and empty row" {
    var buf: [64]u8 = undefined;
    var w: Writer = .fixed(&buf);
    try writeRow(&w, &.{ "", "x" });
    try writeRow(&w, &.{});
    try std.testing.expectEqualStrings(",x\r\n\r\n", w.buffered());
}

test "single empty field is written as quotes" {
    var buf: [64]u8 = undefined;
    var w: Writer = .fixed(&buf);
    try writeRow(&w, &.{""});
    try std.testing.expectEqualStrings("\"\"\r\n", w.buffered());
}

test "plain fields are not quoted" {
    var buf: [64]u8 = undefined;
    var w: Writer = .fixed(&buf);
    try writeRow(&w, &.{ "abc", "  spaced  ", "123" });
    try std.testing.expectEqualStrings("abc,  spaced  ,123\r\n", w.buffered());
}
