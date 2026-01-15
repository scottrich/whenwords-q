/ Test suite for whenwords
/ Based on tests.yaml from whenwords specification

\l qunit.q
\l whenwords.q

\d .test

/ timeago tests (36 tests)
test_timeago_just_now_identical:{.qu.assertEquals["just now";.ww.timeago[1704067200;1704067200];"just now - identical"]};
test_timeago_just_now_30s:{.qu.assertEquals["just now";.ww.timeago[1704067170;1704067200];"just now - 30s"]};
test_timeago_just_now_44s:{.qu.assertEquals["just now";.ww.timeago[1704067156;1704067200];"just now - 44s"]};
test_timeago_1min_45s:{.qu.assertEquals["1 minute ago";.ww.timeago[1704067155;1704067200];"1 minute ago - 45s"]};
test_timeago_1min_89s:{.qu.assertEquals["1 minute ago";.ww.timeago[1704067111;1704067200];"1 minute ago - 89s"]};
test_timeago_2min_90s:{.qu.assertEquals["2 minutes ago";.ww.timeago[1704067110;1704067200];"2 minutes ago - 90s"]};
test_timeago_30min:{.qu.assertEquals["30 minutes ago";.ww.timeago[1704065400;1704067200];"30 minutes ago"]};
test_timeago_44min:{.qu.assertEquals["44 minutes ago";.ww.timeago[1704064560;1704067200];"44 minutes ago"]};
test_timeago_1hr_45min:{.qu.assertEquals["1 hour ago";.ww.timeago[1704064500;1704067200];"1 hour ago - 45min"]};
test_timeago_1hr_89min:{.qu.assertEquals["1 hour ago";.ww.timeago[1704061860;1704067200];"1 hour ago - 89min"]};
test_timeago_2hr_90min:{.qu.assertEquals["2 hours ago";.ww.timeago[1704061800;1704067200];"2 hours ago - 90min"]};
test_timeago_5hr:{.qu.assertEquals["5 hours ago";.ww.timeago[1704049200;1704067200];"5 hours ago"]};
test_timeago_21hr:{.qu.assertEquals["21 hours ago";.ww.timeago[1703991600;1704067200];"21 hours ago"]};
test_timeago_1day_22hr:{.qu.assertEquals["1 day ago";.ww.timeago[1703988000;1704067200];"1 day ago - 22hr"]};
test_timeago_1day_35hr:{.qu.assertEquals["1 day ago";.ww.timeago[1703941200;1704067200];"1 day ago - 35hr"]};
test_timeago_2day_36hr:{.qu.assertEquals["2 days ago";.ww.timeago[1703937600;1704067200];"2 days ago - 36hr"]};
test_timeago_7day:{.qu.assertEquals["7 days ago";.ww.timeago[1703462400;1704067200];"7 days ago"]};
test_timeago_25day:{.qu.assertEquals["25 days ago";.ww.timeago[1701907200;1704067200];"25 days ago"]};
test_timeago_1mon_26day:{.qu.assertEquals["1 month ago";.ww.timeago[1701820800;1704067200];"1 month ago - 26day"]};
test_timeago_1mon_45day:{.qu.assertEquals["1 month ago";.ww.timeago[1700179200;1704067200];"1 month ago - 45day"]};
test_timeago_2mon_46day:{.qu.assertEquals["2 months ago";.ww.timeago[1700092800;1704067200];"2 months ago - 46day"]};
test_timeago_6mon:{.qu.assertEquals["6 months ago";.ww.timeago[1688169600;1704067200];"6 months ago"]};
test_timeago_10mon_319day:{.qu.assertEquals["10 months ago";.ww.timeago[1676505600;1704067200];"10 months ago - 319day"]};
test_timeago_1yr_320day:{.qu.assertEquals["1 year ago";.ww.timeago[1676419200;1704067200];"1 year ago - 320day"]};
test_timeago_1yr_547day:{.qu.assertEquals["1 year ago";.ww.timeago[1656806400;1704067200];"1 year ago - 547day"]};
test_timeago_2yr_548day:{.qu.assertEquals["2 years ago";.ww.timeago[1656720000;1704067200];"2 years ago - 548day"]};
test_timeago_5yr:{.qu.assertEquals["5 years ago";.ww.timeago[1546300800;1704067200];"5 years ago"]};
test_timeago_future_just_now:{.qu.assertEquals["just now";.ww.timeago[1704067230;1704067200];"future - just now"]};
test_timeago_future_1min:{.qu.assertEquals["in 1 minute";.ww.timeago[1704067260;1704067200];"future - 1 minute"]};
test_timeago_future_5min:{.qu.assertEquals["in 5 minutes";.ww.timeago[1704067500;1704067200];"future - 5 minutes"]};
test_timeago_future_1hr:{.qu.assertEquals["in 1 hour";.ww.timeago[1704070200;1704067200];"future - 1 hour"]};
test_timeago_future_3hr:{.qu.assertEquals["in 3 hours";.ww.timeago[1704078000;1704067200];"future - 3 hours"]};
test_timeago_future_1day:{.qu.assertEquals["in 1 day";.ww.timeago[1704150000;1704067200];"future - 1 day"]};
test_timeago_future_2day:{.qu.assertEquals["in 2 days";.ww.timeago[1704240000;1704067200];"future - 2 days"]};
test_timeago_future_1mon:{.qu.assertEquals["in 1 month";.ww.timeago[1706745600;1704067200];"future - 1 month"]};
test_timeago_future_1yr:{.qu.assertEquals["in 1 year";.ww.timeago[1735689600;1704067200];"future - 1 year"]};

/ duration tests (26 tests)
test_duration_zero:{.qu.assertEquals["0 seconds";.ww.duration[0;()!()];"zero seconds"]};
test_duration_1sec:{.qu.assertEquals["1 second";.ww.duration[1;()!()];"1 second"]};
test_duration_45sec:{.qu.assertEquals["45 seconds";.ww.duration[45;()!()];"45 seconds"]};
test_duration_1min:{.qu.assertEquals["1 minute";.ww.duration[60;()!()];"1 minute"]};
test_duration_1min30s:{.qu.assertEquals["1 minute, 30 seconds";.ww.duration[90;()!()];"1 minute 30 seconds"]};
test_duration_2min:{.qu.assertEquals["2 minutes";.ww.duration[120;()!()];"2 minutes"]};
test_duration_1hr:{.qu.assertEquals["1 hour";.ww.duration[3600;()!()];"1 hour"]};
test_duration_1hr1min:{.qu.assertEquals["1 hour, 1 minute";.ww.duration[3661;()!()];"1 hour 1 minute"]};
test_duration_1hr30min:{.qu.assertEquals["1 hour, 30 minutes";.ww.duration[5400;()!()];"1 hour 30 minutes"]};
test_duration_2hr30min:{.qu.assertEquals["2 hours, 30 minutes";.ww.duration[9000;()!()];"2 hours 30 minutes"]};
test_duration_1day:{.qu.assertEquals["1 day";.ww.duration[86400;()!()];"1 day"]};
test_duration_1day2hr:{.qu.assertEquals["1 day, 2 hours";.ww.duration[93600;()!()];"1 day 2 hours"]};
test_duration_7day:{.qu.assertEquals["7 days";.ww.duration[604800;()!()];"7 days"]};
test_duration_1mon:{.qu.assertEquals["1 month";.ww.duration[2592000;()!()];"1 month (30 days)"]};
test_duration_1yr:{.qu.assertEquals["1 year";.ww.duration[31536000;()!()];"1 year (365 days)"]};
test_duration_1yr2mon:{.qu.assertEquals["1 year, 2 months";.ww.duration[36720000;()!()];"1 year 2 months"]};
test_duration_compact_1h1m:{.qu.assertEquals["1h 1m";.ww.duration[3661;`compact`max_units!(1b;2)];"compact - 1h 1m"]};
test_duration_compact_2h30m:{.qu.assertEquals["2h 30m";.ww.duration[9000;`compact`max_units!(1b;2)];"compact - 2h 30m"]};
test_duration_compact_1d2h:{.qu.assertEquals["1d 2h";.ww.duration[93600;`compact`max_units!(1b;2)];"compact - 1d 2h"]};
test_duration_compact_45s:{.qu.assertEquals["45s";.ww.duration[45;`compact`max_units!(1b;2)];"compact - 45s"]};
test_duration_compact_0s:{.qu.assertEquals["0s";.ww.duration[0;`compact`max_units!(1b;2)];"compact - 0s"]};
test_duration_maxunits1_hr:{.qu.assertEquals["1 hour";.ww.duration[3661;`max_units`compact!(1;0b)];"max_units 1 - hours"]};
test_duration_maxunits1_day:{.qu.assertEquals["1 day";.ww.duration[93600;`max_units`compact!(1;0b)];"max_units 1 - days"]};
test_duration_maxunits3:{.qu.assertEquals["1 day, 2 hours, 1 minute";.ww.duration[93661;`max_units`compact!(3;0b)];"max_units 3"]};
test_duration_compact_maxunits1:{.qu.assertEquals["2h";.ww.duration[9000;`compact`max_units!(1b;1)];"compact max_units 1"]};
test_duration_error_negative:{.qu.assertError[{.ww.duration[-100;()!()]};"error - negative seconds"]};

/ .ww.parse_duration tests (33 tests)
test_parse_compact_hm:{.qu.assertEquals[9000;.ww.parse_duration"2h30m";"compact hours minutes"]};
test_parse_compact_space:{.qu.assertEquals[9000;.ww.parse_duration"2h 30m";"compact with space"]};
test_parse_compact_comma:{.qu.assertEquals[9000;.ww.parse_duration"2h, 30m";"compact with comma"]};
test_parse_verbose:{.qu.assertEquals[9000;.ww.parse_duration"2 hours 30 minutes";"verbose"]};
test_parse_verbose_and:{.qu.assertEquals[9000;.ww.parse_duration"2 hours and 30 minutes";"verbose with and"]};
test_parse_verbose_comma_and:{.qu.assertEquals[9000;.ww.parse_duration"2 hours, and 30 minutes";"verbose with comma and"]};
test_parse_decimal_hours:{.qu.assertEquals[9000;.ww.parse_duration"2.5 hours";"decimal hours"]};
test_parse_decimal_compact:{.qu.assertEquals[5400;.ww.parse_duration"1.5h";"decimal compact"]};
test_parse_single_min_verbose:{.qu.assertEquals[5400;.ww.parse_duration"90 minutes";"single unit minutes verbose"]};
test_parse_single_min_compact:{.qu.assertEquals[5400;.ww.parse_duration"90m";"single unit minutes compact"]};
test_parse_single_min:{.qu.assertEquals[5400;.ww.parse_duration"90min";"single unit min"]};
test_parse_colon_hmm:{.qu.assertEquals[9000;.ww.parse_duration"2:30";"colon notation h:mm"]};
test_parse_colon_hmmss:{.qu.assertEquals[5400;.ww.parse_duration"1:30:00";"colon notation h:mm:ss"]};
test_parse_colon_sec:{.qu.assertEquals[330;.ww.parse_duration"0:05:30";"colon notation with seconds"]};
test_parse_days_verbose:{.qu.assertEquals[172800;.ww.parse_duration"2 days";"days verbose"]};
test_parse_days_compact:{.qu.assertEquals[172800;.ww.parse_duration"2d";"days compact"]};
test_parse_weeks_verbose:{.qu.assertEquals[604800;.ww.parse_duration"1 week";"weeks verbose"]};
test_parse_weeks_compact:{.qu.assertEquals[604800;.ww.parse_duration"1w";"weeks compact"]};
test_parse_mixed_verbose:{.qu.assertEquals[95400;.ww.parse_duration"1 day, 2 hours, and 30 minutes";"mixed verbose"]};
test_parse_mixed_compact:{.qu.assertEquals[95400;.ww.parse_duration"1d 2h 30m";"mixed compact"]};
test_parse_seconds_verbose:{.qu.assertEquals[45;.ww.parse_duration"45 seconds";"seconds only verbose"]};
test_parse_seconds_s:{.qu.assertEquals[45;.ww.parse_duration"45s";"seconds compact s"]};
test_parse_seconds_sec:{.qu.assertEquals[45;.ww.parse_duration"45sec";"seconds compact sec"]};
test_parse_hours_hr:{.qu.assertEquals[7200;.ww.parse_duration"2hr";"hours hr"]};
test_parse_hours_hrs:{.qu.assertEquals[7200;.ww.parse_duration"2hrs";"hours hrs"]};
test_parse_minutes_mins:{.qu.assertEquals[1800;.ww.parse_duration"30mins";"minutes mins"]};
test_parse_case_insensitive:{.qu.assertEquals[9000;.ww.parse_duration"2H 30M";"case insensitive"]};
test_parse_whitespace:{.qu.assertEquals[9000;.ww.parse_duration"  2 hours   30 minutes  ";"whitespace tolerance"]};
test_parse_error_empty:{.qu.assertError[{.ww.parse_duration""};"error - empty string"]};
test_parse_error_no_units:{.qu.assertError[{.ww.parse_duration"hello world"};"error - no units"]};
test_parse_error_negative:{.qu.assertError[{.ww.parse_duration"-5 hours"};"error - negative"]};
test_parse_error_just_number:{.qu.assertError[{.ww.parse_duration"42"};"error - just number"]};

/ human_date tests (21 tests) - reference: 2024-01-15 (Mon) = 1705276800
test_human_today:{.qu.assertEquals["Today";.ww.human_date[1705276800;1705276800];"today"]};
test_human_today_diff_time:{.qu.assertEquals["Today";.ww.human_date[1705320000;1705276800];"today - different time"]};
test_human_yesterday:{.qu.assertEquals["Yesterday";.ww.human_date[1705190400;1705276800];"yesterday"]};
test_human_tomorrow:{.qu.assertEquals["Tomorrow";.ww.human_date[1705363200;1705276800];"tomorrow"]};
test_human_last_sunday:{.qu.assertEquals["Yesterday";.ww.human_date[1705190400;1705276800];"last Sunday (yesterday)"]};
test_human_last_saturday:{.qu.assertEquals["Last Saturday";.ww.human_date[1705104000;1705276800];"last Saturday (2 days ago)"]};
test_human_last_friday:{.qu.assertEquals["Last Friday";.ww.human_date[1705017600;1705276800];"last Friday (3 days ago)"]};
test_human_last_thursday:{.qu.assertEquals["Last Thursday";.ww.human_date[1704931200;1705276800];"last Thursday (4 days ago)"]};
test_human_last_wednesday:{.qu.assertEquals["Last Wednesday";.ww.human_date[1704844800;1705276800];"last Wednesday (5 days ago)"]};
test_human_last_tuesday:{.qu.assertEquals["Last Tuesday";.ww.human_date[1704758400;1705276800];"last Tuesday (6 days ago)"]};
test_human_last_monday:{.qu.assertEquals["January 8";.ww.human_date[1704672000;1705276800];"last Monday (7 days ago)"]};
test_human_this_tuesday:{.qu.assertEquals["Tomorrow";.ww.human_date[1705363200;1705276800];"this Tuesday (tomorrow)"]};
test_human_this_wednesday:{.qu.assertEquals["This Wednesday";.ww.human_date[1705449600;1705276800];"this Wednesday (2 days)"]};
test_human_this_thursday:{.qu.assertEquals["This Thursday";.ww.human_date[1705536000;1705276800];"this Thursday (3 days)"]};
test_human_this_sunday:{.qu.assertEquals["This Sunday";.ww.human_date[1705795200;1705276800];"this Sunday (6 days)"]};
test_human_next_monday:{.qu.assertEquals["January 22";.ww.human_date[1705881600;1705276800];"next Monday (7 days)"]};
test_human_same_year_diff_mon:{.qu.assertEquals["March 1";.ww.human_date[1709251200;1705276800];"same year different month"]};
test_human_same_year_end:{.qu.assertEquals["December 31";.ww.human_date[1735603200;1705276800];"same year end of year"]};
test_human_prev_year:{.qu.assertEquals["January 1, 2023";.ww.human_date[1672531200;1705276800];"previous year"]};
test_human_next_year:{.qu.assertEquals["January 6, 2025";.ww.human_date[1736121600;1705276800];"next year"]};

/ date_range tests (9 tests)
test_range_same_day:{.qu.assertEquals["January 15, 2024";.ww.date_range[1705276800;1705276800];"same day"]};
test_range_same_day_diff_time:{.qu.assertEquals["January 15, 2024";.ww.date_range[1705276800;1705320000];"same day different times"]};
test_range_consecutive:{.qu.assertEquals["January 15–16, 2024";.ww.date_range[1705276800;1705363200];"consecutive days same month"]};
test_range_same_month:{.qu.assertEquals["January 15–22, 2024";.ww.date_range[1705276800;1705881600];"same month range"]};
test_range_diff_months:{.qu.assertEquals["January 15 – February 15, 2024";.ww.date_range[1705276800;1707955200];"same year different months"]};
test_range_diff_years:{.qu.assertEquals["December 28, 2023 – January 15, 2024";.ww.date_range[1703721600;1705276800];"different years"]};
test_range_full_year:{.qu.assertEquals["January 1 – December 31, 2024";.ww.date_range[1704067200;1735603200];"full year span"]};
test_range_swapped:{.qu.assertEquals["January 15–22, 2024";.ww.date_range[1705881600;1705276800];"swapped inputs - auto-correct"]};
test_range_multi_year:{.qu.assertEquals["January 1, 2023 – January 1, 2025";.ww.date_range[1672531200;1735689600];"multi-year span"]};

/ Collect all test functions (100h = function type)
allKeys:key `.test;
allVals:{@[value;x;{0N}]}each` sv/:`.test,/:allKeys;
testKeys:allKeys where(100h=type each allVals)and({x like "test_*"}each string allKeys);
testFns:allVals where(100h=type each allVals)and({x like "test_*"}each string allKeys);
testNames:` sv/:`.test,/:testKeys;

\d .

/ Run all tests
.qu.runAll[.test.testFns;.test.testNames]
