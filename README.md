# whenwords for q/kdb+

Human-friendly time formatting and parsing library for q/kdb+.

## Installation

Copy the `q/whenwords.q` file to your q directory and load it:

```q
\l whenwords.q
```

The library provides five functions in the `.ww` namespace: `timeago`, `duration`, `parse_duration`, `human_date`, and `date_range`.

> **Note:** In the future, this library will be packaged as a kdb-x module for easier installation and dependency management.

## Quick Start

```q
/ Load library
\l whenwords.q

/ Relative time
.ww.timeago[1704067110;1704067200]  / "2 minutes ago"

/ Format duration
.ww.duration[9000;()!()]  / "2 hours, 30 minutes"

/ Parse duration string
.ww.parse_duration"2h 30m"  / 9000

/ Contextual dates
.ww.human_date[1705190400;1705276800]  / "Yesterday"

/ Date ranges
.ww.date_range[1705276800;1705881600]  / "January 15–22, 2024"
```

## Functions

### timeago(timestamp, reference) → string

Returns a human-readable relative time string like "3 hours ago" or "in 2 days".

**Parameters:**
- `timestamp`: Unix seconds (long or int)
- `reference`: Unix seconds (long or int) - the "current" time for comparison

**Returns:** String describing the relative time

**Examples:**
```q
ref:1704067200  / 2024-01-01 00:00:00 UTC

.ww.timeago[1704067200;ref]  / "just now" (identical)
.ww.timeago[1704067110;ref]  / "2 minutes ago" (90 seconds)
.ww.timeago[1704049200;ref]  / "5 hours ago"
.ww.timeago[1703462400;ref]  / "7 days ago"
.ww.timeago[1704078000;ref]  / "in 3 hours" (future)
.ww.timeago[1546300800;ref]  / "5 years ago"
```

**Thresholds:**
- 0–44s: "just now"
- 45–89s: "1 minute ago"
- 90s–44min: "N minutes ago"
- 45–89min: "1 hour ago"
- 90min–21hr: "N hours ago"
- 22–35hr: "1 day ago"
- 36hr–25d: "N days ago"
- 26–45d: "1 month ago"
- 46–319d: "N months ago"
- 320–547d: "1 year ago"
- 548d+: "N years ago"

Future times use "in X" instead of "X ago".

### duration(seconds, options) → string

Formats a duration as a human-readable string.

**Parameters:**
- `seconds`: Non-negative number (long, int, or float)
- `options`: Dictionary with optional keys:
  - `compact`: Boolean (default `0b`) - if true, use "2h 30m" format
  - `max_units`: Integer (default `2`) - maximum number of units to display

**Returns:** String describing the duration

**Examples:**
```q
.ww.duration[90;()!()]   / "1 minute, 30 seconds"
.ww.duration[3661;()!()]  / "1 hour, 1 minute"
.ww.duration[9000;()!()]  / "2 hours, 30 minutes"
.ww.duration[86400;()!()]  / "1 day"

/ Compact format
.ww.duration[9000;`compact`max_units!(1b;2)]  / "2h 30m"
.ww.duration[45;`compact`max_units!(1b;2)]   / "45s"

/ Limit units
.ww.duration[93661;`max_units`compact!(1;0b)]  / "1 day"
.ww.duration[93661;`max_units`compact!(3;0b)]  / "1 day, 2 hours, 1 minute"
```

**Units:**
- years (365 days)
- months (30 days)
- days
- hours
- minutes
- seconds

Only non-zero units are shown.

### parse_duration(string) → long

Parses a duration string into seconds.

**Parameters:**
- `string`: Duration string in various formats

**Returns:** Long integer (seconds)

**Accepted Formats:**
- Compact: `"2h30m"`, `"2h 30m"`, `"2h, 30m"`
- Verbose: `"2 hours 30 minutes"`, `"2 hours and 30 minutes"`
- Decimal: `"2.5 hours"`, `"1.5h"`
- Colon notation: `"2:30"` (h:mm), `"1:30:00"` (h:mm:ss)
- Single unit: `"90 minutes"`, `"90m"`, `"2d"`

**Unit Aliases:**
- seconds: s, sec, secs, second, seconds
- minutes: m, min, mins, minute, minutes
- hours: h, hr, hrs, hour, hours
- days: d, day, days
- weeks: w, wk, wks, week, weeks

**Examples:**
```q
.ww.parse_duration"2h30m"  / 9000
.ww.parse_duration"2 hours 30 minutes"  / 9000
.ww.parse_duration"2.5 hours"  / 9000
.ww.parse_duration"2:30"  / 9000
.ww.parse_duration"90 minutes"  / 5400
.ww.parse_duration"1d 2h 30m"  / 95400
.ww.parse_duration"2H 30M"  / 9000 (case insensitive)
```

Errors on empty string, unknown units, negative values, or bare numbers without units.

### human_date(timestamp, reference) → string

Returns a contextual date string relative to a reference date.

**Parameters:**
- `timestamp`: Unix seconds (long or int) - the date to format
- `reference`: Unix seconds (long or int) - the "current" date for context

**Returns:** String with contextual date

**Examples:**
```q
ref:1705276800  / 2024-01-15 00:00:00 UTC (Monday)

.ww.human_date[1705276800;ref]  / "Today"
.ww.human_date[1705190400;ref]  / "Yesterday"
.ww.human_date[1705363200;ref]  / "Tomorrow"
.ww.human_date[1705104000;ref]  / "Last Saturday" (2 days ago)
.ww.human_date[1705449600;ref]  / "This Wednesday" (2 days future)
.ww.human_date[1704672000;ref]  / "January 8" (7+ days ago)
.ww.human_date[1709251200;ref]  / "March 1" (same year)
.ww.human_date[1672531200;ref]  / "January 1, 2023" (different year)
```

**Output Logic:**
- Same day: "Today"
- Previous day: "Yesterday"
- Next day: "Tomorrow"
- 2–6 days ago: "Last {Weekday}"
- 2–6 days future: "This {Weekday}"
- Same year: "{Month} {day}"
- Different year: "{Month} {day}, {year}"

### date_range(start, end) → string

Formats a date range with smart abbreviation to avoid redundancy.

**Parameters:**
- `start`: Unix seconds (long or int) - range start
- `end`: Unix seconds (long or int) - range end

**Returns:** String with formatted date range

**Examples:**
```q
.ww.date_range[1705276800;1705276800]  / "January 15, 2024" (same day)
.ww.date_range[1705276800;1705363200]  / "January 15–16, 2024" (same month)
.ww.date_range[1705276800;1705881600]  / "January 15–22, 2024" (same month)
.ww.date_range[1705276800;1707955200]  / "January 15 – February 15, 2024" (same year)
.ww.date_range[1703721600;1705276800]  / "December 28, 2023 – January 15, 2024" (different years)
.ww.date_range[1704067200;1735603200]  / "January 1 – December 31, 2024" (full year)
```

Automatically corrects swapped inputs (start > end).

## Error Handling

All functions signal errors using q's error mechanism (`'`):

```q
/ Catch errors with protected evaluation
result:@[.ww.timeago;(1704067200;1704067200);{`error,x}];

/ Or trap with dot
result:.[.ww.duration;(9000;()!());{`error,x}];
```

**Error Conditions:**
- `timeago`: (none - pure function)
- `duration`: negative seconds
- `parse_duration`: empty string, unknown units, bare numbers, negative values
- `human_date`: (none - pure function)
- `date_range`: (none - auto-corrects swapped inputs)

## Accepted Types

All timestamp parameters accept Unix seconds as:
- Long integers: `1704067200j`
- Integers: `1704067200i`
- Floats (converted to long): `1704067200.0f`

The `duration` function accepts seconds as long, int, or float (fractional seconds are supported).

The `parse_duration` function accepts character lists (strings) and is case-insensitive.

## Testing

The library includes a comprehensive test suite with 123 tests covering all functions and edge cases.

### Running Tests

To run the full test suite:

```bash
cd q
q tests.q -q
```

This will load the library, run all tests, and display results showing passed/failed/errors.

### Test Framework

Tests use qUnit, a minimal xUnit-style testing framework included in `q/qunit.q`. The test suite (`q/tests.q`) includes:

- **timeago**: 36 tests covering all thresholds and future/past times
- **duration**: 18 tests for formatting, compact mode, max_units, and edge cases
- **parse_duration**: 26 tests for all formats (compact, verbose, colon, decimal)
- **human_date**: 18 tests for contextual dates and weekday names
- **date_range**: 9 tests for all range formats and edge cases
- **Error conditions**: 6 tests for error handling across functions

Expected output when all tests pass:

```
Test Results
============
Passed: 123
Failed: 0
Errors: 0
Total:  123

All tests passed!
```

### Test Coverage

All tests are derived from the whenwords specification (`tests.yaml`) ensuring complete spec compliance.

## Implementation Notes

- All functions are pure (no side effects, no system clock access)
- Timestamps are always in UTC
- Threshold rounding uses half-up (0.5 rounds to 1)
- Month = 30 days, Year = 365 days for duration calculations
- All strings are UTF-8
- English only (version 0.1)

## Development

For q/kdb+ coding guidelines and best practices, see:
- **CLAUDE.md** - Essential guidance for AI coding agents (99 lines)
- **Q_STYLE_GUIDE.md** - Comprehensive human-friendly style reference (764 lines)
