def fail($f): error("hosting.json: \($f) is missing or invalid");
def clean: test("[\\x{0}-\\x{8}\\x{b}\\x{c}\\x{e}-\\x{1f}\\x{fffe}\\x{ffff}]") | not;
def text($max; $f):
  if type == "object" and (keys == ["de","en"])
     and all(.[]; type == "string" and test("\\S") and clean and length <= $max)
  then . else fail($f) end;
def only($allowed; $f): if (keys - $allowed) == [] then . else fail("\($f): unknown field \(keys - $allowed)") end;

[inputs]
| if length == 1 then .[0] else fail("file") end
| only(["id","summary","requirements","note","announcements"]; "file")
| if .id == $module then . else fail("id") end
| (.summary | text(500; "summary")) as $s
| (.requirements | text(500; "requirements")) as $r
| (if has("note") then (.note | text(500; "note")) else null end) as $n
| if (.announcements | type) == "array" and (.announcements | length) > 0 then . else fail("announcements") end
| (.announcements[]
    | only(["id","date","title","text"]; "announcement")
    | if (.id | type) == "string" and (.id | startswith($module + "-") and clean) then . else fail("announcements.id") end
    | if (.date | type) == "string" and (.date as $d | ($d | test("^[0-9]{4}-[0-9]{2}-[0-9]{2}$")) and ($d | strptime("%Y-%m-%d") | mktime | strftime("%Y-%m-%d")) == $d) then . else fail("announcements.date") end
    | (.title | text(500; "announcements.title")), (.text | text(1000; "announcements.text"))) as $a
| if ([.announcements[].id] | length == (unique | length)) then true else fail("announcements.id (duplicate)") end
