-- 一键解锁助手
-- 移除所选项目及其内容中的 com.apple.quarantine，然后按类型打开或挂载。

property appTitle : "一键解锁助手"

on run
	set appPaths to my installedAppPaths()
	if (count of appPaths) is 0 then
		set appNames to {"〔浏览文件…〕"}
		set appPaths to {"__BROWSE__"}
		set pickerPrompt to "没有检测到已安装 App，请选择要处理的文件："
	else
		set appNames to my displayNames(appPaths)
		set appNames to {"〔浏览文件…〕"} & appNames
		set appPaths to {"__BROWSE__"} & appPaths
		set pickerPrompt to "选择要解锁并打开的已安装 App，然后点「打开」："
	end if

	set chosen to choose from list appNames with title appTitle with prompt pickerPrompt OK button name "打开" cancel button name "取消"
	if chosen is false then return
	set selName to item 1 of chosen
	set selPath to item (my indexOf(selName, appNames)) of appPaths
	if selPath is "__BROWSE__" then
		try
			set selectedItems to choose file with prompt "选择要解锁的 App / 镜像 / 压缩包 / 文件夹" with multiple selections allowed
		on error number -128
			return
		end try
		repeat with itemRef in selectedItems
			my unlockAndOpen(contents of itemRef)
		end repeat
		return
	end if
	my unlockAndLaunch(selPath)
end run

on open theItems
	repeat with itemRef in theItems
		my unlockAndOpen(contents of itemRef)
	end repeat
end open

-- ---- 内部函数 ----

on installedAppPaths()
	set thePaths to do shell script "/usr/bin/find /Applications \"$HOME/Applications\" -maxdepth 1 -name '*.app' -type d 2>/dev/null | /usr/bin/sort"
	if thePaths is "" then return {}
	set out to {}
	repeat with aLine in paragraphs of thePaths
		if (contents of aLine) is not "" then set end of out to contents of aLine
	end repeat
	return out
end installedAppPaths

on displayNames(paths)
	set names to {}
	repeat with p in paths
		set base to do shell script "/usr/bin/basename " & quoted form of (contents of p) & " .app"
		if names contains base then
			set parentName to do shell script "/usr/bin/basename " & quoted form of (do shell script "/usr/bin/dirname " & quoted form of (contents of p))
			set base to base & "（" & parentName & "）"
		end if
		set end of names to base
	end repeat
	return names
end displayNames

on indexOf(x, lst)
	repeat with i from 1 to count of lst
		if item i of lst is x then return i
	end repeat
	return 0
end indexOf

on normalizedPOSIXPath(theItem)
	set itemValue to contents of theItem
	set p to POSIX path of itemValue
	if p is not "/" and p ends with "/" then set p to text 1 thru -2 of p
	return p
end normalizedPOSIXPath

on removeQuarantine(p)
	-- find passes each path as its own argument, so spaces and newlines are safe.
	-- List each node's attributes first: absent attributes are normal, while a
	-- listing/deletion error stops processing and is surfaced to the caller.
	set perItemScript to "for item do" & linefeed & ¬
		"  if attrs=$(/usr/bin/xattr \"$item\" 2>&1); then" & linefeed & ¬
		"    if printf '%s\n' \"$attrs\" | /usr/bin/grep -Fxq 'com.apple.quarantine'; then" & linefeed & ¬
		"      /usr/bin/xattr -d com.apple.quarantine \"$item\" || { echo \"Failed to remove quarantine attribute: $item\" >&2; exit 1; }" & linefeed & ¬
		"      attrs=$(/usr/bin/xattr \"$item\" 2>&1) || { echo \"Cannot verify attributes: $attrs\" >&2; exit 1; }" & linefeed & ¬
		"      if printf '%s\n' \"$attrs\" | /usr/bin/grep -Fxq 'com.apple.quarantine'; then echo \"Quarantine attribute remains: $item\" >&2; exit 1; fi" & linefeed & ¬
		"    fi" & linefeed & ¬
		"  else" & linefeed & ¬
		"    echo \"Cannot inspect extended attributes: $attrs\" >&2; exit 1" & linefeed & ¬
		"  fi" & linefeed & ¬
		"done"
	set shellCommand to "/usr/bin/find " & quoted form of p & " -exec /bin/sh -c " & quoted form of perItemScript & " sh {} +"
	try
		do shell script shellCommand
	on error errMsg number errNum
		error "处理隔离标记失败：" & errMsg number errNum
	end try
end removeQuarantine

on displayNameForPath(p)
	try
		return do shell script "/usr/bin/basename " & quoted form of p
	on error
		return p
	end try
end displayNameForPath

on unlockAndLaunch(p)
	if not my confirmProcessing(p) then return
	try
		my removeQuarantine(p)
		do shell script "/usr/bin/open " & quoted form of p
		display dialog "已解锁并打开：" & my displayNameForPath(p) buttons {"好"} default button "好" with icon note
	on error errMsg
		display dialog "处理失败：" & return & my displayNameForPath(p) & return & return & errMsg buttons {"好"} default button "好" with icon stop
	end try
end unlockAndLaunch

on unlockAndOpen(theItem)
	set p to my normalizedPOSIXPath(theItem)
	if not my confirmProcessing(p) then return
	try
		my removeQuarantine(p)
		set lowerPath to do shell script "/usr/bin/printf %s " & quoted form of p & " | /usr/bin/tr '[:upper:]' '[:lower:]'"
		if lowerPath ends with ".app" then
			do shell script "/usr/bin/open " & quoted form of p
			display dialog "已解锁并打开：" & my displayNameForPath(p) buttons {"好"} default button "好" with icon note
		else if lowerPath ends with ".dmg" then
			do shell script "/usr/bin/hdiutil attach " & quoted form of p
			display dialog "已解锁并挂载：" & my displayNameForPath(p) buttons {"好"} default button "好" with icon note
		else if lowerPath ends with ".zip" then
			do shell script "/usr/bin/open " & quoted form of p
			display dialog "已解锁并打开：" & my displayNameForPath(p) buttons {"好"} default button "好" with icon note
		else
			set foundApp to do shell script "/usr/bin/find " & quoted form of p & " -maxdepth 3 -name '*.app' -type d 2>/dev/null | /usr/bin/head -1"
			if foundApp is not "" then
				do shell script "/usr/bin/open " & quoted form of foundApp
				display dialog "已解锁并打开：" & my displayNameForPath(foundApp) buttons {"好"} default button "好" with icon note
			else
				do shell script "/usr/bin/open " & quoted form of p
				display dialog "已解锁并打开：" & my displayNameForPath(p) buttons {"好"} default button "好" with icon note
			end if
		end if
	on error errMsg
		display dialog "处理失败：" & return & my displayNameForPath(p) & return & return & errMsg buttons {"好"} default button "好" with icon stop
	end try
end unlockAndOpen

on confirmProcessing(p)
	set promptText to "即将递归移除所选项目及其内容上的 com.apple.quarantine 隔离标记，然后尝试打开或挂载该项目。" & return & return & ¬
		"这会绕过 Gatekeeper 的下载来源提示。请只继续处理来源可信的文件：" & return & p
	try
		set response to display dialog promptText with title appTitle buttons {"取消", "继续"} default button "取消" cancel button "取消" with icon caution
		return (button returned of response) is "继续"
	on error number -128
		return false
	end try
end confirmProcessing
