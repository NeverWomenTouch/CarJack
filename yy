local cloneref = cloneref or function(x) return x end
function SRV(name) return cloneref(game:GetService(name)) end
local CoreGui = SRV("CoreGui")
local TweenService = SRV("TweenService")
local TextService = SRV("TextService")
local UserInputService = SRV("UserInputService")
local ContextActionService = SRV("ContextActionService")
local HttpService = SRV("HttpService")
local httpService = HttpService
local injectedHttp = http_request or request or syn.request
function translate(text, from, to)
    local encodedText = httpService:UrlEncode(text)
    local url = ("https://translate.googleapis.com/translate_a/single?client=gtx&sl=%s&tl=%s&dt=t&q=%s"):format(from, to, encodedText)

    local success, response = pcall(function()
        return injectedHttp({
            Url = url,
            Method = "GET",
            Headers = { ["User-Agent"] = "Mozilla/5.0" }
        })
    end)

    if not success or not response or (response.StatusCode ~= 200 and response.StatusCode ~= 0) then
        return text
    end

    local body = response.Body or response.body
    if not body or type(body) ~= "string" then
        return text
    end

    local ok, data = pcall(function()
        return httpService:JSONDecode(body)
    end)

    if not ok or not data or not data[1] or not data[1][1] or not data[1][1][1] then
        return text
    end

    return data[1][1][1]
end
function batchTranslate(texts, from, to)
    local results = {}
    if type(texts) ~= "table" or #texts == 0 then return results end
    local maxBatch = 25
    local i = 1
    while i <= #texts do
        local batch = {}
        for j = 0, maxBatch-1 do
            if texts[i+j] then table.insert(batch, texts[i+j]) else break end
        end
        i = i + #batch
        local params = {}
        for _, t in ipairs(batch) do table.insert(params, "&q=" .. httpService:UrlEncode(t)) end
        local url = ("https://translate.googleapis.com/translate_a/single?client=gtx&sl=%s&tl=%s&dt=t%s"):format(from, to, table.concat(params, ""))
        local ok, response = pcall(function()
            return injectedHttp({ Url = url, Method = "GET", Headers = { ["User-Agent"] = "Mozilla/5.0" } })
        end)
        if not ok or not response then
            for _, t in ipairs(batch) do results[t] = t end
        else
            local body = response.Body or response.body
            local parsedOk, data = pcall(function() return httpService:JSONDecode(body) end)
            if not parsedOk or type(data) ~= "table" or type(data[1]) ~= "table" then
                for _, t in ipairs(batch) do results[t] = t end
            else
                        for idx = 1, #batch do
                    local original = batch[idx]
                    local segs = data[1][idx]
                    local out = ""
                    if type(segs) == "table" then
                        for s = 1, #segs do
                            local seg = segs[s]
                            local piece = (type(seg) == "table" and seg[1]) or ""
                                    out = out .. (piece or "")
                        end
                    end
                    if out == "" then out = original end
                    results[original] = out
                end
            end
        end
    end
    return results
end
local MarketplaceService = SRV("MarketplaceService")
local _isfile = (isfile or function() return false end)
local _isfolder = (isfolder or function() return false end)
local _makefolder = (makefolder or function() end)
local _writefile = (writefile or function() end)
local _readfile = (readfile or function() return "" end)
local _listfiles = (listfiles or function() return {} end)
local _delfile = (delfile or function() end)

local Theme, Fonts
function Create(className, props, children)
    local inst = Instance.new(className)
    if props then for k, v in pairs(props) do inst[k] = v end end
    if children then for _, c in ipairs(children) do c.Parent = inst end end

    pcall(function()
        if not inst or not inst.IsA then return end
        if not (inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox")) then return end
        if not (props and props.Font) then return end
        if not (Fonts and type(Fonts) == "table") then return end
        if not (inst.SetAttribute and inst.GetAttribute) then return end

        local f = props.Font
        if f == Fonts.Regular then
            inst:SetAttribute("DendriteFontRole", "Regular")
        elseif f == Fonts.Medium then
            inst:SetAttribute("DendriteFontRole", "Medium")
        elseif f == Fonts.Bold then
            inst:SetAttribute("DendriteFontRole", "Bold")
        end
    end)

    return inst
end
function ParseKeyFromString(name)
    if type(name) ~= "string" then return nil end
    local s = name
    local lower = s:lower()
        if lower == "mouse1" or lower == "mb1" or lower == "mousebutton1" then return Enum.UserInputType.MouseButton1 end
    if lower == "mouse2" or lower == "mb2" or lower == "mousebutton2" then return Enum.UserInputType.MouseButton2 end
    if lower == "backquote" or lower == "grave" or s == "`" or lower == "tilde" or s == "~" then return Enum.KeyCode.Backquote end
    if lower == "printscreen" or lower == "prtsc" or lower == "prtscr" or lower == "print" then return Enum.KeyCode.Print end
    if lower == "scrolllock" or lower == "scrlk" or lower == "scroll" then return Enum.KeyCode.ScrollLock end
    if lower == "pause" or lower == "break" or lower == "pausebreak" then return Enum.KeyCode.Pause end
    if lower == "numlock" or lower == "num" then return Enum.KeyCode.NumLock end
        if lower == "minus" then return Enum.KeyCode.Minus end
    if lower == "equals" or s == "=" then return Enum.KeyCode.Equals end
    if lower == "leftbracket" or lower == "lbracket" or s == "[" then return Enum.KeyCode.LeftBracket end
    if lower == "rightbracket" or lower == "rbracket" or s == "]" then return Enum.KeyCode.RightBracket end
    if lower == "backslash" or s == "\\" then return Enum.KeyCode.BackSlash end
    if lower == "semicolon" or s == ";" then return Enum.KeyCode.Semicolon end
    if lower == "quote" or s == "'" then return Enum.KeyCode.Quote end
    if lower == "comma" or s == "," then return Enum.KeyCode.Comma end
    if lower == "period" then return Enum.KeyCode.Period end
    if lower == "slash" then return Enum.KeyCode.Slash end
    
    if Enum.KeyCode[s] then return Enum.KeyCode[s] end
        local d = s:match("^Keypad(%d)$")
    if d then
        local digitToWord = { ["0"]="Zero", ["1"]="One", ["2"]="Two", ["3"]="Three", ["4"]="Four", ["5"]="Five", ["6"]="Six", ["7"]="Seven", ["8"]="Eight", ["9"]="Nine" }
        local word = digitToWord[d]
        if word and Enum.KeyCode["Keypad" .. word] then
            return Enum.KeyCode["Keypad" .. word]
        end
    end
        local cap = s:match("^Keypad(%a+)$")
    if cap and Enum.KeyCode["Keypad" .. cap] then return Enum.KeyCode["Keypad" .. cap] end
    if s == "KeypadPlus" or s == "+" then return Enum.KeyCode.KeypadPlus end
    if s == "KeypadMinus" or s == "-" then return Enum.KeyCode.KeypadMinus end
    if s == "KeypadMultiply" or lower == "keypadmul" or s == "*" then return Enum.KeyCode.KeypadMultiply end
    if s == "KeypadDivide" or lower == "keypaddiv" or s == "/" then return Enum.KeyCode.KeypadDivide end
    if s == "KeypadPeriod" or lower == "keypaddot" or lower == "keypaddecimal" or s == "." then return Enum.KeyCode.KeypadPeriod end
    if s == "KeypadEnter" then return Enum.KeyCode.KeypadEnter end
    
    if lower == "enter" then return Enum.KeyCode.Return end
    if lower == "esc" or lower == "escape" then return Enum.KeyCode.Escape end
    if lower == "space" or lower == "spacebar" then return Enum.KeyCode.Space end
    
    if Enum.KeyCode[s] then return Enum.KeyCode[s] end
    return nil
end

local function FormatKeyName(key)
    if typeof(key) == "EnumItem" then
        local s = tostring(key):gsub("^Enum%.[^%.]+%.", "")
        local shortcuts = {
            MouseButton1 = "Mouse1", MouseButton2 = "Mouse2", MouseButton3 = "Mouse3",
            ButtonR2 = "R2", ButtonL2 = "L2", ButtonR1 = "R1", ButtonL1 = "L1",
            ButtonA = "A", ButtonB = "B", ButtonX = "X", ButtonY = "Y",
            DPadUp = "DPad↑", DPadDown = "DPad↓", DPadLeft = "DPad←", DPadRight = "DPad→",
            Thumbstick1 = "StickL", Thumbstick2 = "StickR",
            Backspace = "Bksp", Return = "Enter", Space = "Space", Tab = "Tab", Escape = "Esc",
            LeftShift = "LShift", RightShift = "RShift", LeftControl = "LCtrl", RightControl = "RCtrl",
            LeftAlt = "LAlt", RightAlt = "RAlt", CapsLock = "Caps", Insert = "Ins", Delete = "Del",
            Home = "Home", End = "End", PageUp = "PgUp", PageDown = "PgDn",
            Up = "↑", Down = "↓", Left = "←", Right = "→",
            F1 = "F1", F2 = "F2", F3 = "F3", F4 = "F4", F5 = "F5", F6 = "F6", F7 = "F7", F8 = "F8", F9 = "F9", F10 = "F10", F11 = "F11", F12 = "F12"
        }
                shortcuts["Backquote"] = "`"
        shortcuts["Print"] = "PrtSc"
        shortcuts["ScrollLock"] = "ScrLk"
        shortcuts["Pause"] = "Pause"
        shortcuts["NumLock"] = "Num"
        shortcuts["Minus"] = "-"
        shortcuts["Equals"] = "="
        shortcuts["LeftBracket"] = "["
        shortcuts["RightBracket"] = "]"
        shortcuts["BackSlash"] = "\\"
        shortcuts["Semicolon"] = ";"
        shortcuts["Quote"] = "'"
        shortcuts["Comma"] = ","
        shortcuts["Period"] = "."
        shortcuts["Slash"] = "/"
        local wordToDigit = { Zero = "0", One = "1", Two = "2", Three = "3", Four = "4", Five = "5", Six = "6", Seven = "7", Eight = "8", Nine = "9" }
        local cap = s:match("^Keypad(%a+)$")
        if cap and wordToDigit[cap] then
            return "Keypad" .. wordToDigit[cap]
        end
                shortcuts["KeypadEnter"] = "KeypadEnter"
        shortcuts["KeypadPlus"] = "Keypad+"
        shortcuts["KeypadMinus"] = "Keypad-"
        shortcuts["KeypadMultiply"] = "Keypad*"
        shortcuts["KeypadDivide"] = "Keypad/"
        shortcuts["KeypadPeriod"] = "Keypad."
        return shortcuts[s] or s
    elseif type(key) == "string" then
        
        local k = key
        local lower = k:lower()
                if lower == "mouse1" or lower == "mb1" or lower == "mousebutton1" then return "Mouse1" end
        if lower == "mouse2" or lower == "mb2" or lower == "mousebutton2" then return "Mouse2" end
        if lower == "backquote" or lower == "grave" or k == "`" or lower == "tilde" or k == "~" then return "`" end
        if lower == "printscreen" or lower == "prtsc" or lower == "prtscr" or lower == "print" then return "PrtSc" end
        if lower == "scrolllock" or lower == "scrlk" or lower == "scroll" then return "ScrLk" end
        if lower == "pause" or lower == "break" or lower == "pausebreak" then return "Pause" end
        if lower == "numlock" or lower == "num" then return "Num" end
        
        if lower == "backspace" then return "Bksp" end
        if lower == "tab" then return "Tab" end
        if lower == "return" or lower == "enter" then return "Enter" end
        if lower == "escape" or lower == "esc" then return "Esc" end
        if lower == "space" or lower == "spacebar" then return "Space" end
        if lower == "insert" then return "Ins" end
        if lower == "delete" or lower == "del" then return "Del" end
        if lower == "home" then return "Home" end
        if lower == "end" then return "End" end
        if lower == "pageup" or lower == "pgup" then return "PgUp" end
        if lower == "pagedown" or lower == "pgdn" then return "PgDn" end
        if lower == "up" then return "↑" end
        if lower == "down" then return "↓" end
        if lower == "left" then return "←" end
        if lower == "right" then return "→" end
        
        if lower == "minus" or k == "-" then return "-" end
        if lower == "equals" or k == "=" then return "=" end
        if lower == "leftbracket" or lower == "lbracket" or k == "[" then return "[" end
        if lower == "rightbracket" or lower == "rbracket" or k == "]" then return "]" end
        if lower == "backslash" or k == "\\" then return "\\" end
        if lower == "semicolon" or k == ";" then return ";" end
        if lower == "quote" or k == "'" then return "'" end
        if lower == "comma" or k == "," then return "," end
        if lower == "period" or k == "." then return "." end
        if lower == "slash" or k == "/" then return "/" end
        
        local wordToDigit = { Zero = "0", One = "1", Two = "2", Three = "3", Four = "4", Five = "5", Six = "6", Seven = "7", Eight = "8", Nine = "9" }
        local cap = k:match("^Keypad(%a+)$")
        if cap and wordToDigit[cap] then return "Keypad" .. wordToDigit[cap] end
        if k:match("^Keypad%d$") then return k end
        
        if k == "KeypadPlus" or k == "+" then return "Keypad+" end
        if k == "KeypadMinus" or k == "-" then return "Keypad-" end
        if k == "KeypadMultiply" or lower == "keypadmul" or k == "*" then return "Keypad*" end
        if k == "KeypadDivide" or lower == "keypaddiv" or k == "/" then return "Keypad/" end
        if k == "KeypadPeriod" or lower == "keypaddot" or lower == "keypaddecimal" or k == "." then return "Keypad." end
        if k == "KeypadEnter" then return "KeypadEnter" end
        
        if lower == "leftshift" then return "LShift" end
        if lower == "rightshift" then return "RShift" end
        if lower == "leftcontrol" or lower == "lctrl" then return "LCtrl" end
        if lower == "rightcontrol" or lower == "rctrl" then return "RCtrl" end
        if lower == "leftalt" or lower == "lalt" then return "LAlt" end
        if lower == "rightalt" or lower == "ralt" then return "RAlt" end
        if lower == "capslock" then return "Caps" end
        return key
    end
    return "?"
end
local function Round(num, inc) inc = inc or 1 return math.floor(num / inc + 0.5) * inc end
local function Clamp(v, a, b) return (v < a and a) or (v > b and b) or v end
if not math.clamp then
    math.clamp = Clamp
end
Theme = {
    Bg = Color3.fromRGB(12, 14, 13),
    Panel = Color3.fromRGB(18, 20, 19),
    Stroke = Color3.fromRGB(34, 38, 36),
    Accent = Color3.fromRGB(0, 255, 170),
    Accent2 = Color3.fromRGB(0, 220, 150),
    Text = Color3.fromRGB(235, 238, 236),
    SubText = Color3.fromRGB(158, 165, 160),
    Hover = Color3.fromRGB(32, 36, 34),
    Button = Color3.fromRGB(26, 28, 27),
    Good = Color3.fromRGB(0, 255, 170),
    Warn = Color3.fromRGB(240, 180, 70),
    Bad = Color3.fromRGB(235, 80, 90),
    Scrollbar = Color3.fromRGB(50, 54, 52),
    RadarGrid = Color3.fromRGB(58, 64, 61),
    RadarEnemy = Color3.fromRGB(235, 80, 90),
    RadarEnemyOutline = Color3.fromRGB(255, 232, 236),
    RadarAlly = Color3.fromRGB(0, 255, 170),
    RadarLocal = Color3.fromRGB(235, 238, 236),
    RadarLocalOutline = Color3.fromRGB(0, 255, 170),
}
Fonts = {
    Regular = Enum.Font.Gotham,
    Medium = Enum.Font.GothamMedium,
    Bold = Enum.Font.GothamBold,
}

local DefaultTheme = {}
for k, v in pairs(Theme) do DefaultTheme[k] = v end
local DefaultFonts = {}
for k, v in pairs(Fonts) do DefaultFonts[k] = v end
local function T(i, t, p) return TweenService:Create(i, TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), p) end
local function sanitize(s) s = tostring(s or "Game"); s = s:gsub("[^%w%s%-_]", "_"); s = s:gsub("%s+", "_"); return s end
local function Signal()
    local h = {}
    return {
        Connect = function(_, fn)
            local c = {Connected = true}
            h[#h+1] = {fn = fn, c = c}
            function c:Disconnect() self.Connected = false end
            return c
        end,
        Fire = function(_, ...)
            for i=1,#h do local x=h[i]; if x.c.Connected then coroutine.wrap(x.fn)(...) end end
    
        end
    }
end
local Library = { _windows = {}, _controls = {}, _theme = Theme, _fonts = Fonts, _version = "3.1.0", _searchEntries = {}, Flags = {}, _3dPreviews = {} }
Library.LucideIcons = {}
Library.ThirdPartyLicenses = {Lucide = [=[MIT License

Copyright (c) 2025 deividcomsono

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

# Lucide License (ISC)

Lucide Icons (this package's icon sources) are licensed under ISC License. You can view it online directly at <https://lucide.dev/license>.

## ISC License

Copyright (c) for portions of Lucide are held by Cole Bemis 2013-2022 as part of Feather (MIT). All other copyright (c) for Lucide are held by Lucide Contributors 2022.

Permission to use, copy, modify, and/or distribute this software for any purpose with or without fee is hereby granted, provided that the above copyright notice and this permission notice appear in all copies.

THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL WARRANTIES WITH REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR ANY SPECIAL, DIRECT, INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER IN AN ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION, ARISING OUT OF OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.
]=]}
for name,sheet,x,y in ([=[a-arrow-down:1,0,0;a-arrow-up:1,25,0;a-large-small:1,0,25;accessibility:1,50,0;activity:1,25,25;ad:1,0,50;air-vent:1,75,0;airplay:1,50,25;alarm-clock:1,50,50;alarm-clock-check:1,25,50;alarm-clock-minus:1,0,75;alarm-clock-off:1,100,0;alarm-clock-plus:1,75,25;alarm-smoke:1,25,75;align-center-horizontal:1,0,100;align-center-vertical:1,125,0;align-end-horizontal:1,100,25;align-end-vertical:1,75,50;align-horizontal-distribute-center:1,50,75;align-horizontal-distribute-end:1,25,100;align-horizontal-distribute-start:1,0,125;align-horizontal-justify-center:1,150,0;align-horizontal-justify-end:1,125,25;align-horizontal-justify-start:1,100,50;align-horizontal-space-around:1,75,75;align-horizontal-space-between:1,50,100;align-start-horizontal:1,25,125;align-start-vertical:1,0,150;align-vertical-distribute-center:1,175,0;align-vertical-distribute-end:1,150,25;align-vertical-distribute-start:1,125,50;align-vertical-justify-center:1,100,75;align-vertical-justify-end:1,75,100;align-vertical-justify-start:1,50,125;align-vertical-space-around:1,25,150;align-vertical-space-between:1,0,175;ambulance:1,200,0;ampersand:1,175,25;ampersands:1,150,50;amphora:1,125,75;anchor:1,100,100;angle:1,75,125;antenna:1,50,150;anvil:1,25,175;aperture:1,0,200;app-window:1,200,25;app-window-mac:1,225,0;apple:1,175,50;archive:1,100,125;archive-restore:1,150,75;archive-x:1,125,100;armchair:1,75,150;armenian-dram:1,50,175;arrow-big-down:1,0,225;arrow-big-down-dash:1,25,200;arrow-big-left:1,225,25;arrow-big-left-dash:1,250,0;arrow-big-right:1,175,75;arrow-big-right-dash:1,200,50;arrow-big-up:1,125,125;arrow-big-up-dash:1,150,100;arrow-down:1,100,175;arrow-down-0-1:1,100,150;arrow-down-1-0:1,75,175;arrow-down-a-z:1,50,200;arrow-down-from-line:1,25,225;arrow-down-left:1,0,250;arrow-down-narrow-wide:1,275,0;arrow-down-right:1,250,25;arrow-down-to-dot:1,225,50;arrow-down-to-line:1,200,75;arrow-down-up:1,175,100;arrow-down-wide-narrow:1,150,125;arrow-down-z-a:1,125,150;arrow-left:1,0,275;arrow-left-from-line:1,75,200;arrow-left-right:1,50,225;arrow-left-to-line:1,25,250;arrow-right:1,225,75;arrow-right-from-line:1,300,0;arrow-right-left:1,275,25;arrow-right-to-line:1,250,50;arrow-up:1,250,75;arrow-up-0-1:1,200,100;arrow-up-1-0:1,175,125;arrow-up-a-z:1,150,150;arrow-up-down:1,125,175;arrow-up-from-dot:1,100,200;arrow-up-from-line:1,75,225;arrow-up-left:1,50,250;arrow-up-narrow-wide:1,25,275;arrow-up-right:1,0,300;arrow-up-to-line:1,325,0;arrow-up-wide-narrow:1,300,25;arrow-up-z-a:1,275,50;arrows-up-from-line:1,225,100;asterisk:1,200,125;astroid:1,175,150;at-sign:1,150,175;atom:1,125,200;audio-lines:1,50,275;audio-lines-off:1,100,225;audio-lines-x:1,75,250;audio-waveform:1,25,300;award:1,0,325;axe:1,350,0;axis-3d:1,325,25;baby:1,300,50;backpack:1,275,75;badge:1,225,150;badge-alert:1,250,100;badge-cent:1,225,125;badge-check:1,200,150;badge-dollar-sign:1,175,175;badge-euro:1,150,200;badge-indian-rupee:1,125,225;badge-info:1,100,250;badge-japanese-yen:1,75,275;badge-minus:1,50,300;badge-percent:1,25,325;badge-plus:1,0,350;badge-pound-sterling:1,375,0;badge-question-mark:1,350,25;badge-russian-ruble:1,325,50;badge-swiss-franc:1,300,75;badge-turkish-lira:1,275,100;badge-x:1,250,125;baggage-claim:1,200,175;balloon:1,175,200;ban:1,150,225;banana:1,125,250;bandage:1,100,275;bangladeshi-taka:1,75,300;banknote:1,375,25;banknote-arrow-down:1,50,325;banknote-arrow-up:1,25,350;banknote-check:1,0,375;banknote-x:1,400,0;barcode:1,350,50;barrel:1,325,75;baseline:1,300,100;bath:1,275,125;battery:1,100,300;battery-charging:1,250,150;battery-full:1,225,175;battery-low:1,200,200;battery-medium:1,175,225;battery-plus:1,150,250;battery-warning:1,125,275;beaker:1,75,325;bean:1,25,375;bean-off:1,50,350;bed:1,400,25;bed-double:1,0,400;bed-single:1,425,0;beef:1,350,75;beef-off:1,375,50;beer:1,300,125;beer-off:1,325,100;bell:1,100,325;bell-check:1,275,150;bell-dot:1,250,175;bell-electric:1,225,200;bell-minus:1,200,225;bell-off:1,175,250;bell-plus:1,150,275;bell-ring:1,125,300;between-horizontal-end:1,75,350;between-horizontal-start:1,50,375;between-vertical-end:1,25,400;between-vertical-start:1,0,425;biceps-flexed:1,450,0;bike:1,425,25;binary:1,400,50;binoculars:1,375,75;biohazard:1,350,100;bird:1,325,125;birdhouse:1,300,150;bitcoin:1,275,175;blend:1,250,200;blender:1,225,225;blinds:1,200,250;blocks:1,175,275;bluetooth:1,75,375;bluetooth-connected:1,150,300;bluetooth-off:1,125,325;bluetooth-searching:1,100,350;bold:1,50,400;bolt:1,25,425;bomb:1,0,450;bone:1,450,25;bone-fracture:1,475,0;book:1,325,175;book-a:1,425,50;book-alert:1,400,75;book-audio:1,375,100;book-bookmark:1,350,125;book-check:1,325,150;book-copy:1,300,175;book-dashed:1,275,200;book-down:1,250,225;book-headphones:1,225,250;book-heart:1,200,275;book-image:1,175,300;book-key:1,150,325;book-lock:1,125,350;book-minus:1,100,375;book-open:1,25,450;book-open-check:1,75,400;book-open-text:1,50,425;book-plus:1,0,475;book-search:1,500,0;book-text:1,475,25;book-type:1,450,50;book-up:1,400,100;book-up-2:1,425,75;book-user:1,375,125;book-x:1,350,150;bookmark:1,175,325;bookmark-check:1,300,200;bookmark-minus:1,275,225;bookmark-off:1,250,250;bookmark-plus:1,225,275;bookmark-x:1,200,300;boom-box:1,150,350;bot:1,75,425;bot-message-square:1,125,375;bot-off:1,100,400;bottle-wine:1,50,450;bow-arrow:1,25,475;box:1,0,500;boxes:1,525,0;braces:1,500,25;brackets:1,475,50;brain:1,400,125;brain-circuit:1,450,75;brain-cog:1,425,100;brick-wall:1,325,200;brick-wall-fire:1,375,150;brick-wall-shield:1,350,175;bridge:1,300,225;briefcase:1,175,350;briefcase-business:1,275,250;briefcase-conveyor-belt:1,250,275;briefcase-medical:1,225,300;briefcase-plus:1,200,325;bring-to-front:1,150,375;broccoli:1,125,400;broom:1,75,450;broom-sparkles:1,100,425;brush:1,25,500;brush-cleaning:1,50,475;bubbles:1,0,525;bug:1,500,50;bug-off:1,550,0;bug-play:1,525,25;building:1,425,125;building-complex:1,450,100;building-complex-plus:1,475,75;bus:1,375,175;bus-front:1,400,150;cable:1,325,225;cable-car:1,350,200;cake:1,275,275;cake-slice:1,300,250;calculator:1,250,300;calendar:1,300,275;calendar-1:1,225,325;calendar-arrow-down:1,200,350;calendar-arrow-up:1,175,375;calendar-check:1,125,425;calendar-check-2:1,150,400;calendar-chevrons-right:1,100,450;calendar-clock:1,75,475;calendar-cog:1,50,500;calendar-days:1,25,525;calendar-fold:1,0,550;calendar-heart:1,575,0;calendar-minus:1,525,50;calendar-minus-2:1,550,25;calendar-off:1,500,75;calendar-plus:1,450,125;calendar-plus-2:1,475,100;calendar-range:1,425,150;calendar-search:1,400,175;calendar-sync:1,375,200;calendar-x:1,325,250;calendar-x-2:1,350,225;calendars:1,275,300;camera:1,225,350;camera-off:1,250,325;can:1,175,400;can-soda:1,200,375;candy:1,100,475;candy-cane:1,150,425;candy-off:1,125,450;cannabis:1,50,525;cannabis-off:1,75,500;captions:1,0,575;captions-off:1,25,550;car:1,525,75;car-battery:1,600,0;car-front:1,575,25;car-taxi-front:1,550,50;caravan:1,500,100;card-sim:1,475,125;carrot:1,450,150;carton:1,400,200;carton-off:1,425,175;case-lower:1,375,225;case-sensitive:1,350,250;case-upper:1,325,275;cassette-tape:1,300,300;cast:1,275,325;castle:1,250,350;cat:1,225,375;cctv:1,175,425;cctv-off:1,200,400;chart-area:1,150,450;chart-bar:1,25,575;chart-bar-big:1,125,475;chart-bar-decreasing:1,100,500;chart-bar-increasing:1,75,525;chart-bar-stacked:1,50,550;chart-candlestick:1,0,600;chart-column:1,525,100;chart-column-big:1,625,0;chart-column-decreasing:1,600,25;chart-column-increasing:1,575,50;chart-column-stacked:1,550,75;chart-gantt:1,500,125;chart-line:1,475,150;chart-network:1,450,175;chart-no-axes-column:1,375,250;chart-no-axes-column-decreasing:1,425,200;chart-no-axes-column-increasing:1,400,225;chart-no-axes-combined:1,350,275;chart-no-axes-gantt:1,325,300;chart-pie:1,300,325;chart-scatter:1,275,350;chart-spline:1,250,375;check:1,175,450;check-check:1,225,400;check-line:1,200,425;chef-hat:1,150,475;cherry:1,125,500;chess-bishop:1,100,525;chess-king:1,75,550;chess-knight:1,50,575;chess-pawn:1,25,600;chess-queen:1,0,625;chess-rook:1,650,0;chevron-down:1,625,25;chevron-first:1,600,50;chevron-last:1,575,75;chevron-left:1,550,100;chevron-right:1,525,125;chevron-up:1,500,150;chevrons-down:1,450,200;chevrons-down-up:1,475,175;chevrons-left:1,375,275;chevrons-left-right:1,400,250;chevrons-left-right-ellipsis:1,425,225;chevrons-right:1,325,325;chevrons-right-left:1,350,300;chevrons-up:1,275,375;chevrons-up-down:1,300,350;church:1,250,400;cigarette:1,200,450;cigarette-off:1,225,425;circle:1,425,275;circle-alert:1,175,475;circle-arrow-down:1,150,500;circle-arrow-left:1,125,525;circle-arrow-out-down-left:1,100,550;circle-arrow-out-down-right:1,75,575;circle-arrow-out-up-left:1,50,600;circle-arrow-out-up-right:1,25,625;circle-arrow-right:1,0,650;circle-arrow-up:1,675,0;circle-check:1,625,50;circle-check-big:1,650,25;circle-chevron-down:1,600,75;circle-chevron-left:1,575,100;circle-chevron-right:1,550,125;circle-chevron-up:1,525,150;circle-dashed:1,475,200;circle-dashed-check:1,500,175;circle-divide:1,450,225;circle-dollar-sign:1,425,250;circle-dot:1,375,300;circle-dot-dashed:1,400,275;circle-ellipsis:1,350,325;circle-equal:1,325,350;circle-euro:1,300,375;circle-fading-arrow-up:1,275,400;circle-fading-plus:1,250,425;circle-gauge:1,225,450;circle-minus:1,200,475;circle-off:1,175,500;circle-parking:1,125,550;circle-parking-off:1,150,525;circle-pause:1,100,575;circle-percent:1,75,600;circle-pile:1,50,625;circle-play:1,25,650;circle-plus:1,0,675;circle-pound-sterling:1,700,0;circle-power:1,675,25;circle-question-mark:1,650,50;circle-slash:1,600,100;circle-slash-2:1,625,75;circle-small:1,575,125;circle-star:1,550,150;circle-stop:1,525,175;circle-user:1,475,225;circle-user-round:1,500,200;circle-x:1,450,250;circuit-board:1,400,300;citrus:1,375,325;clapperboard:1,350,350;clef-alto:1,325,375;clef-bass:1,300,400;clef-treble:1,275,425;clipboard:1,725,0;clipboard-check:1,250,450;clipboard-clock:1,225,475;clipboard-copy:1,200,500;clipboard-list:1,175,525;clipboard-minus:1,150,550;clipboard-paste:1,125,575;clipboard-pen:1,75,625;clipboard-pen-line:1,100,600;clipboard-plus:1,50,650;clipboard-type:1,25,675;clipboard-x:1,0,700;clock:1,200,525;clock-1:1,700,25;clock-10:1,675,50;clock-11:1,650,75;clock-12:1,625,100;clock-2:1,600,125;clock-3:1,575,150;clock-4:1,550,175;clock-5:1,525,200;clock-6:1,500,225;clock-7:1,475,250;clock-8:1,450,275;clock-9:1,425,300;clock-alert:1,400,325;clock-arrow-down:1,375,350;clock-arrow-left:1,350,375;clock-arrow-right:1,325,400;clock-arrow-up:1,300,425;clock-check:1,275,450;clock-fading:1,250,475;clock-plus:1,225,500;closed-caption:1,175,550;cloud:1,450,300;cloud-alert:1,150,575;cloud-backup:1,125,600;cloud-check:1,100,625;cloud-cog:1,75,650;cloud-download:1,50,675;cloud-drizzle:1,25,700;cloud-fog:1,0,725;cloud-hail:1,750,0;cloud-lightning:1,725,25;cloud-moon:1,675,75;cloud-moon-rain:1,700,50;cloud-off:1,650,100;cloud-rain:1,600,150;cloud-rain-wind:1,625,125;cloud-snow:1,575,175;cloud-sun:1,525,225;cloud-sun-rain:1,550,200;cloud-sync:1,500,250;cloud-upload:1,475,275;cloudy:1,425,325;clover:1,400,350;club:1,375,375;code:1,325,425;code-xml:1,350,400;coffee:1,300,450;cog:1,275,475;coins:1,250,500;columns-2:1,225,525;columns-3:1,175,575;columns-3-cog:1,200,550;columns-4:1,150,600;combine:1,125,625;command:1,100,650;compass:1,75,675;component:1,50,700;computer:1,25,725;concierge-bell:1,0,750;cone:1,775,0;construction:1,750,25;contact:1,700,75;contact-round:1,725,50;container:1,675,100;contrast:1,650,125;cookie:1,625,150;cooking-pot:1,600,175;copy:1,450,325;copy-check:1,575,200;copy-minus:1,550,225;copy-plus:1,525,250;copy-slash:1,500,275;copy-x:1,475,300;copyleft:1,425,350;copyright:1,400,375;corner-down-left:1,375,400;corner-down-right:1,350,425;corner-left-down:1,325,450;corner-left-up:1,300,475;corner-right-down:1,275,500;corner-right-up:1,250,525;corner-up-left:1,225,550;corner-up-right:1,200,575;cpu:1,175,600;creative-commons:1,150,625;credit-card:1,0,775;credit-card-check:1,125,650;credit-card-minus:1,100,675;credit-card-plus:1,75,700;credit-card-reader:1,50,725;credit-card-x:1,25,750;croissant:1,800,0;crop:1,775,25;cross:1,750,50;crosshair:1,725,75;crown:1,700,100;cuboid:1,675,125;cup-soda:1,650,150;cupcake:1,625,175;currency:1,600,200;cylinder:1,575,225;dam:1,550,250;database:1,300,500;database-arrow-down:1,525,275;database-arrow-up:1,500,300;database-backup:1,475,325;database-check:1,450,350;database-minus:1,425,375;database-plus:1,400,400;database-search:1,375,425;database-x:1,350,450;database-zap:1,325,475;decimals-arrow-left:1,275,525;decimals-arrow-right:1,250,550;delete:1,225,575;dessert:1,200,600;diameter:1,175,625;diamond:1,75,725;diamond-minus:1,150,650;diamond-percent:1,125,675;diamond-plus:1,100,700;dice-1:1,50,750;dice-2:1,25,775;dice-3:1,0,800;dice-4:1,825,0;dice-5:1,800,25;dice-6:1,775,50;dices:1,750,75;diff:1,725,100;disc:1,625,200;disc-2:1,700,125;disc-3:1,675,150;disc-album:1,650,175;divide:1,600,225;dna:1,550,275;dna-off:1,575,250;dock:1,525,300;dog:1,500,325;dollar-sign:1,475,350;dome:1,450,375;donut:1,425,400;door-closed:1,325,500;door-closed-cog:1,400,425;door-closed-locked:1,375,450;door-closed-package:1,350,475;door-open:1,300,525;door-stairwell:1,275,550;dot:1,250,575;download:1,225,600;drafting-compass:1,200,625;drama:1,175,650;drill:1,150,675;drone:1,125,700;droplet:1,75,750;droplet-off:1,100,725;droplets:1,50,775;drum:1,25,800;drumstick:1,0,825;dumbbell:1,850,0;ear:1,800,50;ear-off:1,825,25;earth:1,750,100;earth-lock:1,775,75;eclipse:1,725,125;egg:1,650,200;egg-fried:1,700,150;egg-off:1,675,175;eject:1,625,225;ellipse:1,600,250;ellipsis:1,550,300;ellipsis-vertical:1,575,275;engine:1,525,325;equal:1,425,425;equal-approximately:1,475,375;equal-approximately-not:1,500,350;equal-not:1,450,400;eraser:1,400,450;ethernet-port:1,375,475;euro:1,350,500;ev-charger:1,325,525;expand:1,300,550;external-link:1,275,575;eye:1,175,675;eye-closed:1,250,600;eye-dashed:1,225,625;eye-off:1,200,650;face-angry:1,150,700;face-expressionless:1,125,725;face-grinning:1,100,750;face-neutral:1,75,775;face-slightly-frowning:1,50,800;face-slightly-smiling:1,0,850;face-slightly-smiling-plus:1,25,825;factory:1,875,0;fan:1,850,25;fast-forward:1,825,50;faucet:1,800,75;feather:1,775,100;fence:1,750,125;ferris-wheel:1,725,150;file:1,275,625;file-archive:1,700,175;file-axis-3d:1,675,200;file-badge:1,650,225;file-box:1,625,250;file-braces:1,575,300;file-braces-corner:1,600,275;file-chart-column:1,525,350;file-chart-column-increasing:1,550,325;file-chart-line:1,500,375;file-chart-pie:1,475,400;file-check:1,425,450;file-check-corner:1,450,425;file-clock:1,400,475;file-code:1,350,525;file-code-corner:1,375,500;file-cog:1,325,550;file-diff:1,300,575;file-digit:1,275,600;file-down:1,250,625;file-exclamation-point:1,225,650;file-headphone:1,200,675;file-heart:1,175,700;file-image:1,150,725;file-input:1,125,750;file-key:1,100,775;file-lock:1,75,800;file-minus:1,25,850;file-minus-corner:1,50,825;file-music:1,0,875;file-output:1,900,0;file-pen:1,850,50;file-pen-line:1,875,25;file-play:1,825,75;file-plus:1,775,125;file-plus-corner:1,800,100;file-question-mark:1,750,150;file-scan:1,725,175;file-search:1,675,225;file-search-corner:1,700,200;file-signal:1,650,250;file-sliders:1,625,275;file-spreadsheet:1,600,300;file-stack:1,575,325;file-symlink:1,550,350;file-terminal:1,525,375;file-text:1,500,400;file-type:1,450,450;file-type-corner:1,475,425;file-up:1,425,475;file-user:1,400,500;file-video-camera:1,375,525;file-volume:1,350,550;file-x:1,300,600;file-x-corner:1,325,575;files:1,250,650;film:1,225,675;fingerprint-pattern:1,200,700;fire-extinguisher:1,175,725;fish:1,100,800;fish-off:1,150,750;fish-symbol:1,125,775;fishing-hook:1,75,825;fishing-rod:1,50,850;flag:1,900,25;flag-off:1,25,875;flag-triangle-left:1,0,900;flag-triangle-right:1,925,0;flame:1,850,75;flame-kindling:1,875,50;flashlight:1,800,125;flashlight-off:1,825,100;flask-conical:1,750,175;flask-conical-off:1,775,150;flask-round:1,725,200;flower:1,675,250;flower-2:1,700,225;focus:1,650,275;fold-horizontal:1,625,300;fold-vertical:1,600,325;folder:1,800,150;folder-archive:1,575,350;folder-bookmark:1,550,375;folder-check:1,525,400;folder-clock:1,500,425;folder-closed:1,475,450;folder-code:1,450,475;folder-cog:1,425,500;folder-dot:1,400,525;folder-down:1,375,550;folder-git:1,325,600;folder-git-2:1,350,575;folder-heart:1,300,625;folder-input:1,275,650;folder-kanban:1,250,675;folder-key:1,225,700;folder-lock:1,200,725;folder-minus:1,175,750;folder-open:1,125,800;folder-open-dot:1,150,775;folder-output:1,100,825;folder-pen:1,75,850;folder-plus:1,50,875;folder-root:1,25,900;folder-search:1,950,0;folder-search-2:1,0,925;folder-symlink:1,925,25;folder-sync:1,900,50;folder-tree:1,875,75;folder-up:1,850,100;folder-x:1,825,125;folders:1,775,175;footprints:1,750,200;forklift:1,725,225;form:1,700,250;forward:1,675,275;frame:1,650,300;fuel:1,625,325;fullscreen:1,600,350;funnel:1,525,425;funnel-plus:1,575,375;funnel-x:1,550,400;galaxy:1,500,450;gallery-horizontal:1,450,500;gallery-horizontal-end:1,475,475;gallery-thumbnails:1,425,525;gallery-vertical:1,375,575;gallery-vertical-end:1,400,550;gamepad:1,300,650;gamepad-2:1,350,600;gamepad-directional:1,325,625;gap-horizontal:1,275,675;gap-vertical:1,250,700;gauge:1,225,725;gavel:1,200,750;gem:1,175,775;georgian-lari:1,150,800;germ:1,100,850;germ-off:1,125,825;ghost:1,75,875;gift:1,50,900;git-branch:1,975,0;git-branch-minus:1,25,925;git-branch-plus:1,0,950;git-commit-horizontal:1,950,25;git-commit-vertical:1,925,50;git-compare:1,875,100;git-compare-arrows:1,900,75;git-fork:1,850,125;git-graph:1,825,150;git-merge:1,775,200;git-merge-conflict:1,800,175;git-pull-request:1,625,350;git-pull-request-arrow:1,750,225;git-pull-request-closed:1,725,250;git-pull-request-create:1,675,300;git-pull-request-create-arrow:1,700,275;git-pull-request-draft:1,650,325;glass-water:1,600,375;glasses:1,575,400;globe:1,425,550;globe-check:1,550,425;globe-code:1,525,450;globe-lock:1,500,475;globe-off:1,475,500;globe-x:1,450,525;goal:1,400,575;gpu:1,375,600;graduation-cap:1,350,625;grape:1,325,650;grid-2x2:1,225,750;grid-2x2-check:1,300,675;grid-2x2-plus:1,275,700;grid-2x2-x:1,250,725;grid-3x2:1,200,775;grid-3x3:1,175,800;grip:1,100,875;grip-horizontal:1,150,825;grip-vertical:1,125,850;group:1,75,900;guitar:1,50,925;ham:1,25,950;hamburger:1,0,975;hammer:1,975,25;hand:1,775,225;hand-coins:1,950,50;hand-fist:1,925,75;hand-grab:1,900,100;hand-heart:1,875,125;hand-helping:1,850,150;hand-metal:1,825,175;hand-platter:1,800,200;handbag:1,750,250;handshake:1,725,275;hard-drive:1,650,350;hard-drive-download:1,700,300;hard-drive-upload:1,675,325;hard-hat:1,625,375;hash:1,600,400;hat-glasses:1,575,425;haze:1,550,450;hd:1,525,475;hdmi-port:1,500,500;heading:1,325,675;heading-1:1,475,525;heading-2:1,450,550;heading-3:1,425,575;heading-4:1,400,600;heading-5:1,375,625;heading-6:1,350,650;headphone-off:1,300,700;headphones:1,275,725;headset:1,250,750;heart:1,50,950;heart-crack:1,225,775;heart-handshake:1,200,800;heart-minus:1,175,825;heart-off:1,150,850;heart-plus:1,125,875;heart-pulse:1,100,900;heart-x:1,75,925;heater:1,25,975;helicopter:1,975,50;hexagon:1,950,75;highlighter:1,925,100;hop:1,875,150;hop-off:1,900,125;hospital:1,850,175;hotel:1,825,200;hourglass:1,775,250;hourglass-cog:1,800,225;house:1,625,400;house-cog:1,750,275;house-heart:1,725,300;house-plug:1,700,325;house-plus:1,675,350;house-wifi:1,650,375;houses:1,600,425;ice-cream-bowl:1,575,450;ice-cream-cone:1,550,475;id-card:1,500,525;id-card-lanyard:1,525,500;image:1,300,725;image-down:1,475,550;image-minus:1,450,575;image-off:1,425,600;image-play:1,400,625;image-plus:1,375,650;image-up:1,350,675;image-upscale:1,325,700;images:1,275,750;import:1,250,775;inbox:1,225,800;indian-rupee:1,200,825;infinity:1,175,850;info:1,150,875;inspection-panel:1,125,900;italic:1,100,925;iteration-ccw:1,75,950;iteration-cw:1,50,975;iv-bag:1,975,75;japanese-yen:1,950,100;joystick:1,925,125;kanban:1,900,150;kayak:1,875,175;kazakh-tenge:1,850,200;key:1,775,275;key-round:1,825,225;key-square:1,800,250;keyboard:1,700,350;keyboard-music:1,750,300;keyboard-off:1,725,325;lambda:1,675,375;lamp:1,525,525;lamp-ceiling:1,650,400;lamp-desk:1,625,425;lamp-floor:1,600,450;lamp-wall-down:1,575,475;lamp-wall-up:1,550,500;land-plot:1,500,550;landmark:1,475,575;languages:1,450,600;laptop:1,375,675;laptop-minimal:1,400,650;laptop-minimal-check:1,425,625;lasso:1,325,725;lasso-select:1,350,700;layer-arrow-down:1,300,750;layer-arrow-up:1,275,775;layers:1,125,925;layers-2:1,250,800;layers-arrow-down:1,225,825;layers-arrow-up:1,200,850;layers-minus:1,175,875;layers-plus:1,150,900;layout-arrow-down:1,100,950;layout-arrow-right:1,75,975;layout-dashboard:1,975,100;layout-freeform:1,950,125;layout-grid:1,900,175;layout-grid-circles:1,925,150;layout-list:1,875,200;layout-panel-left:1,850,225;layout-panel-top:1,825,250;layout-template:1,800,275;leaf:1,775,300;leafy-green:1,750,325;lectern:1,725,350;lens-concave:1,700,375;lens-convex:1,675,400;letters:1,650,425;library:1,600,475;library-big:1,625,450;life-buoy:1,575,500;ligature:1,550,525;lightbulb:1,500,575;lightbulb-off:1,525,550;lighthouse:1,475,600;line-dot-bottom-vertical:1,450,625;line-dot-left-horizontal:1,425,650;line-dot-right-horizontal:1,400,675;line-dot-top-vertical:1,375,700;line-squiggle:1,350,725;line-style:1,325,750;link:1,250,825;link-2:1,275,800;link-2-off:1,300,775;list:1,550,550;list-check:1,225,850;list-checks:1,200,875;list-chevrons-down-up:1,175,900;list-chevrons-up-down:1,150,925;list-clock:1,125,950;list-collapse:1,100,975;list-end:1,975,125;list-filter:1,925,175;list-filter-plus:1,950,150;list-indent-decrease:1,900,200;list-indent-increase:1,875,225;list-minus:1,850,250;list-music:1,825,275;list-ordered:1,800,300;list-plus:1,775,325;list-restart:1,750,350;list-sort-ascending:1,725,375;list-sort-descending:1,700,400;list-start:1,675,425;list-todo:1,650,450;list-tree:1,625,475;list-video:1,600,500;list-x:1,575,525;loader:1,475,625;loader-circle:1,525,575;loader-pinwheel:1,500,600;locate:1,400,700;locate-fixed:1,450,650;locate-off:1,425,675;lock:1,300,800;lock-keyhole:1,350,750;lock-keyhole-open:1,375,725;lock-open:1,325,775;log-in:1,275,825;log-out:1,250,850;logs:1,225,875;lollipop:1,200,900;luggage:1,175,925;magnet:1,150,950;mail:1,725,400;mail-badge:1,125,975;mail-check:1,975,150;mail-clock:1,950,175;mail-minus:1,925,200;mail-open:1,900,225;mail-pen:1,875,250;mail-plus:1,850,275;mail-question-mark:1,825,300;mail-search:1,800,325;mail-warning:1,775,350;mail-x:1,750,375;mailbox:1,700,425;mails:1,675,450;map:1,250,875;map-minus:1,650,475;map-pin:1,325,800;map-pin-check:1,600,525;map-pin-check-inside:1,625,500;map-pin-house:1,575,550;map-pin-minus:1,525,600;map-pin-minus-inside:1,550,575;map-pin-off:1,500,625;map-pin-pen:1,475,650;map-pin-plus:1,425,700;map-pin-plus-inside:1,450,675;map-pin-search:1,400,725;map-pin-x:1,350,775;map-pin-x-inside:1,375,750;map-pinned:1,300,825;map-plus:1,275,850;mars:1,200,925;mars-stroke:1,225,900;martini:1,175,950;maximize:1,975,175;maximize-2:1,150,975;medal:1,950,200;megaphone:1,900,250;megaphone-off:1,925,225;memory-stick:1,875,275;menu:1,850,300;merge:1,825,325;message-circle:1,500,650;message-circle-check:1,800,350;message-circle-code:1,775,375;message-circle-dashed:1,725,425;message-circle-dashed-check:1,750,400;message-circle-heart:1,700,450;message-circle-more:1,675,475;message-circle-off:1,650,500;message-circle-plus:1,625,525;message-circle-question-mark:1,600,550;message-circle-reply:1,575,575;message-circle-warning:1,550,600;message-circle-x:1,525,625;message-square:1,900,275;message-square-check:1,475,675;message-square-code:1,450,700;message-square-dashed:1,425,725;message-square-diff:1,400,750;message-square-dot:1,375,775;message-square-heart:1,350,800;message-square-lock:1,325,825;message-square-more:1,300,850;message-square-off:1,275,875;message-square-plus:1,250,900;message-square-quote:1,225,925;message-square-reply:1,200,950;message-square-share:1,175,975;message-square-text:1,975,200;message-square-warning:1,950,225;message-square-x:1,925,250;messages-circle:1,875,300;messages-square:1,850,325;metronome:1,825,350;mic:1,700,475;mic-audio-lines:1,800,375;mic-off:1,775,400;mic-signal:1,750,425;mic-vocal:1,725,450;microchip:1,675,500;microscope:1,650,525;microwave:1,625,550;midi-port:1,600,575;milestone:1,575,600;milk:1,525,650;milk-off:1,550,625;minimize:1,475,700;minimize-2:1,500,675;minus:1,450,725;mirror-rectangular:1,425,750;mirror-round:1,400,775;monitor:1,825,375;monitor-check:1,375,800;monitor-cloud:1,350,825;monitor-cog:1,325,850;monitor-dot:1,300,875;monitor-down:1,275,900;monitor-off:1,250,925;monitor-pause:1,225,950;monitor-pc:1,200,975;monitor-play:1,975,225;monitor-smartphone:1,950,250;monitor-speaker:1,925,275;monitor-stop:1,900,300;monitor-up:1,875,325;monitor-x:1,850,350;moon:1,775,425;moon-star:1,800,400;mop:1,725,475;mop-sparkles:1,750,450;mosque:1,700,500;motorbike:1,675,525;mountain:1,625,575;mountain-snow:1,650,550;mouse:1,400,800;mouse-left:1,600,600;mouse-off:1,575,625;mouse-pointer:1,450,750;mouse-pointer-2:1,525,675;mouse-pointer-2-off:1,550,650;mouse-pointer-ban:1,500,700;mouse-pointer-click:1,475,725;mouse-right:1,425,775;mouth:1,350,850;mouth-off:1,375,825;move:1,775,450;move-3d:1,325,875;move-diagonal:1,275,925;move-diagonal-2:1,300,900;move-down:1,975,250;move-down-left:1,250,950;move-down-right:1,225,975;move-horizontal:1,950,275;move-left:1,925,300;move-right:1,900,325;move-up:1,825,400;move-up-left:1,875,350;move-up-right:1,850,375;move-vertical:1,800,425;music:1,675,550;music-2:1,750,475;music-3:1,725,500;music-4:1,700,525;navigation:1,575,650;navigation-2:1,625,600;navigation-2-off:1,650,575;navigation-off:1,600,625;nepali-rupee:1,550,675;network:1,525,700;newspaper:1,500,725;nfc:1,475,750;non-binary:1,450,775;notebook:1,325,900;notebook-dot:1,425,800;notebook-pen:1,400,825;notebook-tabs:1,375,850;notebook-text:1,350,875;notepad-text:1,275,950;notepad-text-dashed:1,300,925;nut:1,975,275;nut-off:1,250,975;octagon:1,850,400;octagon-alert:1,950,300;octagon-minus:1,925,325;octagon-pause:1,900,350;octagon-x:1,875,375;omega:1,825,425;option:1,800,450;orbit:1,775,475;origami:1,750,500;package:1,550,700;package-2:1,725,525;package-check:1,700,550;package-minus:1,675,575;package-open:1,650,600;package-plus:1,625,625;package-search:1,600,650;package-x:1,575,675;paint-bucket:1,525,725;paint-roller:1,500,750;paintbrush:1,450,800;paintbrush-vertical:1,475,775;palette:1,425,825;panda:1,400,850;panel-bottom:1,300,950;panel-bottom-close:1,375,875;panel-bottom-dashed:1,350,900;panel-bottom-open:1,325,925;panel-left:1,900,375;panel-left-close:1,275,975;panel-left-dashed:1,975,300;panel-left-open:1,950,325;panel-left-right-dashed:1,925,350;panel-right:1,800,475;panel-right-close:1,875,400;panel-right-dashed:1,850,425;panel-right-open:1,825,450;panel-top:1,675,600;panel-top-bottom-dashed:1,775,500;panel-top-close:1,750,525;panel-top-dashed:1,725,550;panel-top-open:1,700,575;panels-left-bottom:1,650,625;panels-right-bottom:1,625,650;panels-top-left:1,600,675;paper-bag:1,575,700;paperclip:1,550,725;parasol:1,525,750;parentheses:1,500,775;park:1,475,800;parking-meter:1,450,825;party-popper:1,425,850;pause:1,400,875;paw-print:1,375,900;pc-case:1,350,925;pen:1,950,350;pen-line:1,325,950;pen-off:1,300,975;pen-tool:1,975,325;pencil:1,825,475;pencil-line:1,925,375;pencil-off:1,900,400;pencil-ruler:1,875,425;pencil-sparkles:1,850,450;pentagon:1,800,500;percent:1,775,525;person-standing:1,750,550;phi:1,725,575;philippine-peso:1,700,600;phone:1,525,775;phone-call:1,675,625;phone-forwarded:1,650,650;phone-incoming:1,625,675;phone-missed:1,600,700;phone-off:1,575,725;phone-outgoing:1,550,750;pi:1,500,800;piano:1,475,825;pickaxe:1,450,850;picture-in-picture:1,400,900;picture-in-picture-2:1,425,875;piggy-bank:1,375,925;pilcrow:1,975,350;pilcrow-left:1,350,950;pilcrow-right:1,325,975;pill:1,925,400;pill-bottle:1,950,375;pin:1,875,450;pin-off:1,900,425;pipette:1,850,475;pizza:1,825,500;plane:1,750,575;plane-landing:1,800,525;plane-takeoff:1,775,550;plant-pot:1,725,600;play:1,675,650;play-off:1,700,625;playing-card:1,650,675;playing-cards:1,600,725;playing-cards-fan:1,625,700;plug:1,525,800;plug-2:1,575,750;plug-zap:1,550,775;plus:1,500,825;pocket-knife:1,475,850;podium:1,450,875;pointer:1,400,925;pointer-off:1,425,900;popcorn:1,375,950;popsicle:1,350,975;pound-sterling:1,975,375;power:1,925,425;power-off:1,950,400;presentation:1,900,450;printer:1,800,550;printer-3d:1,875,475;printer-check:1,850,500;printer-x:1,825,525;projector:1,775,575;proportions:1,750,600;puzzle:1,725,625;pyramid:1,700,650;qr-code:1,675,675;quote:1,650,700;rabbit:1,625,725;radar:1,600,750;radiation:1,575,775;radical:1,550,800;radio:1,450,900;radio-off:1,525,825;radio-receiver:1,500,850;radio-tower:1,475,875;radius:1,425,925;rainbow:1,400,950;rat:1,375,975;ratio:1,975,400;receipt:1,725,650;receipt-cent:1,950,425;receipt-euro:1,925,450;receipt-indian-rupee:1,900,475;receipt-japanese-yen:1,875,500;receipt-pound-sterling:1,850,525;receipt-russian-ruble:1,825,550;receipt-swiss-franc:1,800,575;receipt-text:1,775,600;receipt-turkish-lira:1,750,625;rectangle-circle:1,700,675;rectangle-ellipsis:1,675,700;rectangle-goggles:1,650,725;rectangle-horizontal:1,625,750;rectangle-vertical:1,600,775;recycle:1,575,800;redo:1,500,875;redo-2:1,550,825;redo-dot:1,525,850;refresh-ccw:1,450,925;refresh-ccw-dot:1,475,900;refresh-cw:1,400,975;refresh-cw-off:1,425,950;refrigerator:1,975,425;regex:1,950,450;remove-formatting:1,925,475;repeat:1,825,575;repeat-1:1,900,500;repeat-2:1,875,525;repeat-off:1,850,550;replace:1,775,625;replace-all:1,800,600;reply:1,725,675;reply-all:1,750,650;rewind:1,700,700;ribbon:1,675,725;road:1,650,750;robot-arm:1,625,775;robot-vacuum:1,600,800;rocket:1,575,825;rocking-chair:1,550,850;roller-coaster:1,525,875;rose:1,500,900;rotate-3d:1,475,925;rotate-ccw:1,950,475;rotate-ccw-clock:1,450,950;rotate-ccw-key:1,425,975;rotate-ccw-square:1,975,450;rotate-cw:1,850,575;rotate-cw-clock:1,925,500;rotate-cw-fading-clock:1,900,525;rotate-cw-square:1,875,550;route:1,800,625;route-off:1,825,600;router:1,775,650;rows-2:1,750,675;rows-3:1,725,700;rows-4:1,700,725;rss:1,675,750;rugby-ball:1,650,775;ruler:1,600,825;ruler-dimension-line:1,625,800;russian-ruble:1,575,850;sailboat:1,550,875;salad:1,525,900;sandwich:1,500,925;satellite:1,450,975;satellite-dish:1,475,950;saudi-riyal:1,975,475;save:1,825,625;save-all:1,950,500;save-check:1,925,525;save-off:1,900,550;save-pen:1,875,575;save-plus:1,850,600;scale:1,775,675;scale-3d:1,800,650;scaling:1,750,700;scan:1,475,975;scan-barcode:1,725,725;scan-box:1,700,750;scan-eye:1,675,775;scan-face:1,650,800;scan-heart:1,625,825;scan-line:1,600,850;scan-qr-code:1,575,875;scan-search:1,550,900;scan-square:1,525,925;scan-text:1,500,950;school:1,975,500;scissors:1,925,550;scissors-line-dashed:1,950,525;scooter:1,900,575;screen-share:1,850,625;screen-share-off:1,875,600;scroll:1,800,675;scroll-text:1,825,650;search:1,650,825;search-alert:1,775,700;search-check:1,750,725;search-code:1,725,750;search-slash:1,700,775;search-x:1,675,800;section:1,625,850;send:1,550,925;send-horizontal:1,600,875;send-to-back:1,575,900;separator-horizontal:1,525,950;separator-vertical:1,500,975;server:1,875,625;server-cog:1,975,525;server-crash:1,950,550;server-off:1,925,575;server-plus:1,900,600;settings:1,825,675;settings-2:1,850,650;shapes:1,800,700;share:1,750,750;share-2:1,775,725;sheet:1,725,775;shell:1,700,800;shelving-unit:1,675,825;shield:1,750,775;shield-alert:1,650,850;shield-ban:1,625,875;shield-check:1,600,900;shield-cog:1,550,950;shield-cog-corner:1,575,925;shield-ellipsis:1,525,975;shield-half:1,975,550;shield-keyhole:1,950,575;shield-lock:1,925,600;shield-minus:1,900,625;shield-off:1,875,650;shield-plus:1,850,675;shield-question-mark:1,825,700;shield-user:1,800,725;shield-x:1,775,750;ship:1,675,850;ship-cargo:1,725,800;ship-wheel:1,700,825;shirt:1,650,875;shopping-bag:1,625,900;shopping-basket:1,600,925;shopping-cart:1,975,575;shopping-cart-minus:1,575,950;shopping-cart-plus:1,550,975;shovel:1,950,600;shower-head:1,925,625;shredder:1,900,650;shrimp:1,850,700;shrimp-off:1,875,675;shrink:1,825,725;shrub:1,800,750;shuffle:1,775,775;sigma:1,750,800;signal:1,625,925;signal-high:1,725,825;signal-low:1,700,850;signal-medium:1,675,875;signal-zero:1,650,900;signature:1,600,950;signpost:1,975,600;signpost-big:1,575,975;siren:1,950,625;skip-back:1,925,650;skip-forward:1,900,675;skull:1,875,700;slash:1,850,725;slice:1,825,750;sliders-horizontal:1,800,775;sliders-vertical:1,775,800;smartphone:1,700,875;smartphone-charging:1,750,825;smartphone-nfc:1,725,850;snail:1,675,900;snowflake:1,650,925;soap-dispenser-droplet:1,625,950;sofa:1,600,975;solar-panel:1,975,625;soup:1,950,650;space:1,925,675;spade:1,900,700;sparkle:1,875,725;sparkles:1,850,750;speaker:1,825,775;speech:1,800,800;spell-check:1,750,850;spell-check-2:1,775,825;spline:1,700,900;spline-pointer:1,725,875;split:1,675,925;spool:1,650,950;sport-shoe:1,625,975;spotlight:1,975,650;spray-can:1,950,675;sprout:1,925,700;square:1,875,925;square-activity:1,900,725;square-arrow-down:1,825,800;square-arrow-down-left:1,875,750;square-arrow-down-right:1,850,775;square-arrow-left:1,800,825;square-arrow-out-down-left:1,775,850;square-arrow-out-down-right:1,750,875;square-arrow-out-up-left:1,725,900;square-arrow-out-up-right:1,700,925;square-arrow-right:1,975,675;square-arrow-right-enter:1,675,950;square-arrow-right-exit:1,650,975;square-arrow-up:1,900,750;square-arrow-up-left:1,950,700;square-arrow-up-right:1,925,725;square-asterisk:1,875,775;square-bookmark:1,850,800;square-bottom-dashed-scissors:1,825,825;square-centerline-dashed-horizontal:1,800,850;square-centerline-dashed-vertical:1,775,875;square-chart-gantt:1,750,900;square-check:1,700,950;square-check-big:1,725,925;square-chevron-down:1,675,975;square-chevron-left:1,975,700;square-chevron-right:1,950,725;square-chevron-up:1,925,750;square-code:1,900,775;square-dashed:1,950,750;square-dashed-bottom:1,850,825;square-dashed-bottom-code:1,875,800;square-dashed-kanban:1,825,850;square-dashed-mouse-pointer:1,800,875;square-dashed-plus:1,775,900;square-dashed-text:1,750,925;square-dashed-top-solid:1,725,950;square-dashed-x:1,975,725;square-dashed-x-corner:1,700,975;square-dimensions:1,925,775;square-divide:1,900,800;square-dot:1,875,825;square-equal:1,850,850;square-exclamation-point:1,825,875;square-function:1,800,900;square-kanban:1,775,925;square-library:1,750,950;square-m:1,725,975;square-menu:1,975,750;square-minus:1,950,775;square-mouse-pointer:1,925,800;square-off:1,900,825;square-parking:1,850,875;square-parking-off:1,875,850;square-pause:1,825,900;square-pen:1,800,925;square-percent:1,775,950;square-pi:1,750,975;square-pilcrow:1,975,775;square-play:1,950,800;square-plus:1,925,825;square-power:1,900,850;square-radical:1,875,875;square-round-corner:1,850,900;square-scissors:1,825,925;square-sigma:1,800,950;square-slash:1,775,975;square-sparkles:1,975,800;square-split-horizontal:1,950,825;square-split-vertical:1,925,850;square-square:1,900,875;square-stack:1,875,900;square-star:1,850,925;square-stop:1,825,950;square-terminal:1,800,975;square-text:1,975,825;square-user:1,925,875;square-user-round:1,950,850;square-x:1,900,900;squares-exclude:1,850,950;squares-intersect:1,825,975;squares-subtract:1,975,850;squares-unite:1,950,875;squircle:1,900,925;squircle-dashed:1,925,900;squirrel:1,875,950;stamp:1,850,975;star:1,950,925;star-check:1,975,875;star-half:1,950,900;star-minus:1,925,925;star-off:1,900,950;star-plus:1,875,975;star-x:1,975,900;step-back:1,925,950;step-forward:1,900,975;stethoscope:1,975,925;sticker:1,950,950;sticky-note:2,25,0;sticky-note-check:1,925,975;sticky-note-minus:1,975,950;sticky-note-off:1,950,975;sticky-note-plus:1,975,975;sticky-note-x:2,0,0;sticky-notes:2,0,25;stone:2,50,0;store:2,25,25;stretch-horizontal:2,0,50;stretch-vertical:2,75,0;strikethrough:2,50,25;subscript:2,25,50;summary:2,0,75;sun:2,0,100;sun-dim:2,100,0;sun-medium:2,75,25;sun-moon:2,50,50;sun-snow:2,25,75;sunrise:2,125,0;sunset:2,100,25;superscript:2,75,50;swatch-book:2,50,75;swiss-franc:2,25,100;switch-camera:2,0,125;sword:2,150,0;swords:2,125,25;syringe:2,100,50;table:2,100,75;table-2:2,75,75;table-cells-merge:2,50,100;table-cells-split:2,25,125;table-columns-split:2,0,150;table-of-contents:2,175,0;table-properties:2,150,25;table-rows-split:2,125,50;tablet:2,50,125;tablet-smartphone:2,75,100;tablets:2,25,150;tag:2,175,25;tag-plus:2,0,175;tag-x:2,200,0;tags:2,150,50;tally-1:2,125,75;tally-2:2,100,100;tally-3:2,75,125;tally-4:2,50,150;tally-5:2,25,175;tangent:2,0,200;target:2,225,0;telescope:2,200,25;tent:2,150,75;tent-tree:2,175,50;terminal:2,125,100;test-tube:2,75,150;test-tube-diagonal:2,100,125;test-tubes:2,50,175;text-align-center:2,25,200;text-align-end:2,0,225;text-align-justify:2,175,75;text-align-justify-center:2,250,0;text-align-justify-end:2,225,25;text-align-justify-start:2,200,50;text-align-start:2,150,100;text-cursor:2,100,150;text-cursor-input:2,125,125;text-initial:2,75,175;text-quote:2,50,200;text-search:2,25,225;text-wrap:2,0,250;theater:2,275,0;thermometer:2,200,75;thermometer-snowflake:2,250,25;thermometer-sun:2,225,50;thumbs-down:2,175,100;thumbs-up:2,150,125;tic-tac-toe:2,125,150;ticket:2,275,25;ticket-check:2,100,175;ticket-minus:2,75,200;ticket-percent:2,50,225;ticket-plus:2,25,250;ticket-slash:2,0,275;ticket-x:2,300,0;tickets:2,225,75;tickets-plane:2,250,50;timeline:2,200,100;timer:2,125,175;timer-off:2,175,125;timer-reset:2,150,150;toggle-left:2,100,200;toggle-right:2,75,225;toilet:2,50,250;tool-case:2,25,275;toolbox:2,0,300;toothbrush:2,300,25;toothbrush-sparkles:2,325,0;tornado:2,275,50;torus:2,250,75;touchpad:2,200,125;touchpad-off:2,225,100;towel-rack:2,175,150;tower-control:2,150,175;toy-brick:2,125,200;tractor:2,100,225;traffic-cone:2,75,250;trailer:2,50,275;train-front:2,0,325;train-front-tunnel:2,25,300;train-track:2,350,0;tram-front:2,325,25;transgender:2,300,50;trash:2,250,100;trash-off:2,275,75;tree-deciduous:2,225,125;tree-palm:2,200,150;tree-pine:2,175,175;trees:2,150,200;trending-down:2,125,225;trending-up:2,75,275;trending-up-down:2,100,250;triangle:2,375,0;triangle-alert:2,50,300;triangle-dashed:2,25,325;triangle-right:2,0,350;triangles-centerline-dashed-horizontal:2,350,25;triangles-centerline-dashed-vertical:2,325,50;trophy:2,300,75;truck:2,250,125;truck-electric:2,275,100;tube-lotion:2,225,150;turkish-lira:2,200,175;turntable:2,175,200;turtle:2,150,225;tv:2,75,300;tv-minimal:2,100,275;tv-minimal-play:2,125,250;type:2,25,350;type-outline:2,50,325;umbrella:2,400,0;umbrella-off:2,0,375;underline:2,375,25;undo:2,300,100;undo-2:2,350,50;undo-dot:2,325,75;unfold-horizontal:2,275,125;unfold-vertical:2,250,150;ungroup:2,225,175;university:2,200,200;unlink:2,150,250;unlink-2:2,175,225;unplug:2,125,275;upload:2,100,300;usb:2,50,350;usb-c-port:2,75,325;user:2,375,75;user-check:2,25,375;user-cog:2,0,400;user-group:2,425,0;user-key:2,400,25;user-lock:2,375,50;user-minus:2,350,75;user-pen:2,325,100;user-plus:2,300,125;user-round:2,25,400;user-round-arrow-left:2,275,150;user-round-check:2,250,175;user-round-cog:2,225,200;user-round-group:2,200,225;user-round-key:2,175,250;user-round-minus:2,150,275;user-round-pen:2,125,300;user-round-plus:2,100,325;user-round-search:2,75,350;user-round-x:2,50,375;user-search:2,0,425;user-shield:2,450,0;user-star:2,425,25;user-x:2,400,50;users:2,325,125;users-round:2,350,100;utensils:2,275,175;utensils-crossed:2,300,150;utility-pole:2,250,200;van:2,225,225;variable:2,200,250;vault:2,175,275;vector-polygon:2,150,300;vector-square:2,125,325;vegan:2,100,350;venetian-mask:2,75,375;venus:2,25,425;venus-and-mars:2,50,400;vibrate:2,475,0;vibrate-off:2,0,450;video:2,425,50;video-off:2,450,25;videotape:2,400,75;view:2,375,100;virus:2,325,150;virus-off:2,350,125;voicemail:2,300,175;volleyball:2,275,200;volume:2,150,325;volume-1:2,250,225;volume-2:2,225,250;volume-off:2,200,275;volume-x:2,175,300;vote:2,125,350;wallet:2,50,425;wallet-cards:2,100,375;wallet-minimal:2,75,400;wallpaper:2,25,450;wand:2,475,25;wand-sparkles:2,0,475;warehouse:2,450,50;washing-machine:2,425,75;watch:2,400,100;waves-arrow-down:2,375,125;waves-arrow-up:2,350,150;waves-horizontal:2,325,175;waves-ladder:2,300,200;waves-vertical:2,275,225;waypoints:2,250,250;webcam:2,200,300;webcam-off:2,225,275;webhook:2,150,350;webhook-off:2,175,325;weight:2,100,400;weight-tilde:2,125,375;wheat:2,50,450;wheat-off:2,75,425;whistle:2,25,475;whole-word:2,475,50;wifi:2,275,250;wifi-cog:2,450,75;wifi-high:2,425,100;wifi-low:2,400,125;wifi-off:2,375,150;wifi-pen:2,350,175;wifi-sync:2,325,200;wifi-zero:2,300,225;wind:2,200,325;wind-arrow-down:2,250,275;wind-arrow-up:2,225,300;wine:2,150,375;wine-off:2,175,350;workflow:2,125,400;worm:2,100,425;wrench:2,50,475;wrench-off:2,75,450;x:2,450,100;x-line-top:2,475,75;zap:2,400,150;zap-off:2,425,125;zodiac-aquarius:2,375,175;zodiac-aries:2,350,200;zodiac-cancer:2,325,225;zodiac-capricorn:2,300,250;zodiac-gemini:2,275,275;zodiac-leo:2,250,300;zodiac-libra:2,225,325;zodiac-ophiuchus:2,200,350;zodiac-pisces:2,175,375;zodiac-sagittarius:2,150,400;zodiac-scorpio:2,125,425;zodiac-taurus:2,100,450;zodiac-virgo:2,75,475;zoom-in:2,475,100;zoom-out:2,450,125]=]):gmatch("([%w%-]+):(%d+),(%d+),(%d+)") do Library.LucideIcons[name]={tonumber(sheet),tonumber(x),tonumber(y)} end
do
    local sheets={"rbxassetid://136111683851629","rbxassetid://135883070486325"}
    local pending,images={},setmetatable({},{__mode="k"})
    function Library:GetIcon(name)
        name=tostring(name):lower():gsub("^lucide%-","")
        local icon=self.LucideIcons[name=="trash-2" and "trash" or name]
        return icon and {Image=sheets[icon[1]],ImageRectOffset=Vector2.new(icon[2],icon[3]),ImageRectSize=Vector2.new(24,24)} or nil
    end
    function Library:ApplyIcon(image,name)
        local icon=self:GetIcon(name)
        if not icon then return false end
        for key,value in pairs(icon) do image[key]=value end
        image.ScaleType=Enum.ScaleType.Stretch
        image.ResampleMode=Enum.ResamplerMode.Default
        image.ImageTransparency=0
        local sheet=icon.Image==sheets[1] and 1 or 2
        images[image]={sheet,icon.Image}
        if not pending[sheet] and type(getcustomasset)=="function" and type(writefile)=="function" and type(makefolder)=="function" then
            pending[sheet]=true
            task.spawn(function()
                pcall(function()
                    local folder="DendriteIcons/lucide-d64d9e669ba2"
                    pcall(makefolder,"DendriteIcons");pcall(makefolder,folder)
                    local path=folder.."/"..sheet..".png"
                    local ok,bytes=pcall(function() return readfile(path) end)
                    if not ok or type(bytes)~="string" or bytes:sub(1,8)~="\137PNG\r\n\26\n" then
                        bytes=game:HttpGet("https://raw.githubusercontent.com/notpoiu/lucide-roblox-direct/d64d9e669ba2b9aad9491dbbf6a8443b3ffd173d/spritesheets/"..sheet..".png")
                        assert(type(bytes)=="string" and #bytes<8388608 and bytes:sub(1,8)=="\137PNG\r\n\26\n")
                        writefile(path,bytes)
                    end
                    local asset=getcustomasset(path)
                    assert(type(asset)=="string" and asset~="")
                    local previous=sheets[sheet];sheets[sheet]=asset
                    for node,entry in pairs(images) do if entry[1]==sheet and node.Parent and node.Image==previous then node.Image=asset end end
                end)
            end)
        end
        return true
    end
end
Library.SnowSettings = {Enabled=true,MaxFlakes=96}
Library.MascotSettings = {Enabled=true,Image="rbxassetid://138945895877127",Size=Vector2.new(64,96),Seat=0.62}
Library.GlobalChatSettings = {
    ServerIp = "77.216.221.135",
    Endpoint = "https://77.216.221.135",
    CredentialFolder = "DendriteChat",
    MessageHistoryLimit = 60,
    Slowmode = 1,
    InitialHistoryLimit = 10,
    MaxLength = 1000,
    SpamCount = 7,
    NotifySound = true,
    SendTimeout = 15,
    Preview = false,
    AutoTab = true
}
Library.FormatKeyName = FormatKeyName
Library._globalRGBSync = Library._globalRGBSync or { active = false, listeners = {}, leader = nil, color = nil, phase = nil, s = nil, v = nil }
Library._globalPulseSync = Library._globalPulseSync or { active = false, listeners = {}, leader = nil, color = nil, phase = nil, s = nil, baseV = nil }
Library._radarThemeKeys = Library._radarThemeKeys or {
    RadarGrid = true,
    RadarEnemy = true,
    RadarEnemyOutline = true,
    RadarAlly = true,
    RadarLocal = true,
    RadarLocalOutline = true,
}
Library._roundToggles = Library._roundToggles ~= false
Library._toggleStyleListeners = Library._toggleStyleListeners or {}

function Library:GetRoundToggles()
    return self._roundToggles == true
end

function Library:_notifyToggleStyleListeners(immediate)
    local list = self._toggleStyleListeners or {}
    local isRound = self:GetRoundToggles()
    for i = 1, #list do
        local fn = list[i]
        if type(fn) == "function" then
            pcall(fn, isRound, immediate == true)
        end
    end
end

function Library:_registerToggleStyleListener(fn)
    if type(fn) ~= "function" then return nil end
    self._toggleStyleListeners = self._toggleStyleListeners or {}
    table.insert(self._toggleStyleListeners, fn)
    pcall(fn, self:GetRoundToggles(), true)
    return fn
end

function Library:SetRoundToggles(enabled, silent)
    enabled = (enabled == true)
    local changed = self._roundToggles ~= enabled
    self._roundToggles = enabled
    if changed or not silent then
        self:_notifyToggleStyleListeners(true)
        if changed then
            task.delay(0.28, function()
                if Library and Library._roundToggles == enabled then
                    Library:_notifyToggleStyleListeners(true)
                end
            end)
        end
    end
end

local _luvC3 = Color3.new
local _luvBlack = _luvC3(0, 0, 0)
local _luvClamp = math.clamp

local function _rgbToLuv(c)
    local r, g, b = c.R, c.G, c.B
    r = r < 0.0404482362771076 and r / 12.92 or 0.87941546140213 * (r + 0.055) ^ 2.4
    g = g < 0.0404482362771076 and g / 12.92 or 0.87941546140213 * (g + 0.055) ^ 2.4
    b = b < 0.0404482362771076 and b / 12.92 or 0.87941546140213 * (b + 0.055) ^ 2.4
    local y = 0.2125862307855956 * r + 0.71517030370341085 * g + 0.0722004986433362 * b
    local z = 3.6590806972265883 * r + 11.4426895800574232 * g + 4.1149915024264843 * b
    local l = y > 0.008856451679035631 and 116 * y ^ (1 / 3) - 16 or 903.296296296296 * y
    if z > 1e-15 then
        local x = 0.9257063972951867 * r - 0.8333736323779866 * g - 0.09209820666085898 * b
        return l, l * x / z, l * (9 * y / z - 0.46832)
    end
    return l, -0.19783 * l, -0.46832 * l
end

local function _luvToRgb(l, u, v)
    if l < 0.0197955 then return _luvBlack end
    local u2 = u / l + 0.19783
    local v2 = v / l + 0.46832
    local yy = (l + 16) / 116
    yy = yy > 0.206896551724137931 and yy * yy * yy or 0.12841854934601665 * yy - 0.01771290335807126
    local xx = yy * u2 / v2
    local zz = yy * ((3 - 0.75 * u2) / v2 - 5)
    local r = 7.2914074 * xx - 1.5372080 * yy - 0.4986286 * zz
    local g = -2.1800940 * xx + 1.8757561 * yy + 0.0415175 * zz
    local b = 0.1253477 * xx - 0.2040211 * yy + 1.0569959 * zz
    if r < 0 and r < g and r < b then
        r, g, b = 0, g - r, b - r
    elseif g < 0 and g < b then
        r, g, b = r - g, 0, b - g
    elseif b < 0 then
        r, g, b = r - b, g - b, 0
    end
    return _luvC3(
        _luvClamp(r < 3.1306684425e-3 and 12.92 * r or 1.055 * r ^ (1 / 2.4) - 0.055, 0, 1),
        _luvClamp(g < 3.1306684425e-3 and 12.92 * g or 1.055 * g ^ (1 / 2.4) - 0.055, 0, 1),
        _luvClamp(b < 3.1306684425e-3 and 12.92 * b or 1.055 * b ^ (1 / 2.4) - 0.055, 0, 1)
    )
end

local function luvLerp(c0, c1, t)
    local l0, u0, v0 = _rgbToLuv(c0)
    local l1, u1, v1 = _rgbToLuv(c1)
    return _luvToRgb((1 - t) * l0 + t * l1, (1 - t) * u0 + t * u1, (1 - t) * v0 + t * v1)
end

local _rainbowKeypoints = {
    Color3.fromHSV(0 / 6, 1, 1),
    Color3.fromHSV(1 / 6, 1, 1),
    Color3.fromHSV(2 / 6, 1, 1),
    Color3.fromHSV(3 / 6, 1, 1),
    Color3.fromHSV(4 / 6, 1, 1),
    Color3.fromHSV(5 / 6, 1, 1),
}

local function luvRainbow(t, s, v)
    t = t % 1
    local segCount = #_rainbowKeypoints
    local pos = t * segCount
    local idx = math.floor(pos)
    local frac = pos - idx
    local c0 = _rainbowKeypoints[(idx % segCount) + 1]
    local c1 = _rainbowKeypoints[((idx + 1) % segCount) + 1]
    local base = luvLerp(c0, c1, frac)
    if s < 1 or v < 1 then
        local h2, _, _ = Color3.toHSV(base)
        return Color3.fromHSV(h2, s, v)
    end
    return base
end

local function luvPulse(t, s, baseV, pulseT)
    local full = luvRainbow(t, s, baseV)
    local dim = luvRainbow(t, s, math.max(baseV * 0.15, 0.05))
    return luvLerp(dim, full, pulseT)
end

local function _pickAnyKey(t)
    for k,_ in pairs(t or {}) do
        return k
    end
    return nil
end

local function syncRGBColor(color, sourceId)
    local bus = Library and Library._globalRGBSync
    if not bus or not bus.active then return end
    if not sourceId then return end
    bus.listeners = bus.listeners or {}
    if bus.leader ~= nil and bus.listeners[bus.leader] == nil then
        bus.leader = nil
        bus.color = nil
    end
    if bus.leader == nil then
        bus.leader = sourceId
    elseif bus.leader ~= sourceId then
        return
    end
    bus.color = color
    for id, listener in pairs(bus.listeners) do
        if id ~= sourceId then
            pcall(listener, color, sourceId)
        end
    end
end

local function syncPulseColor(color, sourceId)
    local bus = Library and Library._globalPulseSync
    if not bus or not bus.active then return end
    if not sourceId then return end
    bus.listeners = bus.listeners or {}
    if bus.leader ~= nil and bus.listeners[bus.leader] == nil then
        bus.leader = nil
        bus.color = nil
    end
    if bus.leader == nil then
        bus.leader = sourceId
    elseif bus.leader ~= sourceId then
        return
    end
    bus.color = color
    for id, listener in pairs(bus.listeners) do
        if id ~= sourceId then
            pcall(listener, color, sourceId)
        end
    end
end

Library._translationCache = Library._translationCache or {}
Library._translationOriginals = Library._translationOriginals or {}

function Library:TranslateTo(to)
    if not to or to == "" then to = "en" end

    self._translationNonce = (self._translationNonce or 0) + 1
    local nonce = self._translationNonce

    self._translationLang = to
    local root = self._rootGui
    if not root then
        for _, g in pairs(CoreGui:GetChildren()) do
            if g:IsA("ScreenGui") and g.Name == self._screenGuiName then root = g break end
        end
        if not root then
            if not self._translationWaitRootConn then
                self._translationWaitRootConn = self:_connect(CoreGui.ChildAdded, function(g)
                    if not g or not g:IsA("ScreenGui") then return end
                    local ok = false
                    if self._screenGuiName and g.Name == self._screenGuiName then
                        ok = true
                    else
                        pcall(function()
                            if g:FindFirstChild("Header", true) and g:FindFirstChild("Sidebar", true) then
                                ok = true
                            end
                        end)
                    end
                    if ok then
                        self._rootGui = g
                        self:_connect(g.Destroying, function()
                            self._rootGui = nil
                        end)
                        self:TranslateTo(self._translationLang or to)
                    end
                end)
            end
            return
        end
    end
    if not root then return end

    if self._translationNonce ~= nonce then return end

    local cache = self._translationCache
    local originals = self._translationOriginals
    local function isNoTranslate(inst)
        local ok, v = pcall(function()
            if inst and inst.GetAttribute then
                return inst:GetAttribute("DendriteNoTranslate")
            end
        end)
        return ok and v == true
    end
    local function store(inst)
        if originals[inst] then return end
        originals[inst] = {}
        pcall(function()
            if inst and inst.Text ~= nil then
                originals[inst].Text = inst.Text
            end
        end)
        pcall(function()
            if inst and inst.PlaceholderText ~= nil then
                originals[inst].PlaceholderText = inst.PlaceholderText
            end
        end)
    end
    local texts = {}
    local instMapText = {}
    local instMapPlaceholder = {}
    for _, inst in ipairs(root:GetDescendants()) do
        if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
            store(inst)
            if isNoTranslate(inst) then
                
            else
                local o = originals[inst]
                local origText = o and o.Text
                if origText and origText ~= "" then
                    if not instMapText[origText] then instMapText[origText] = {} table.insert(texts, origText) end
                    table.insert(instMapText[origText], inst)
                end
                local origPlaceholder = o and o.PlaceholderText
                if origPlaceholder and origPlaceholder ~= "" then
                    if not instMapPlaceholder[origPlaceholder] then instMapPlaceholder[origPlaceholder] = {} table.insert(texts, origPlaceholder) end
                    table.insert(instMapPlaceholder[origPlaceholder], inst)
                end
            end
        end
    end
    local uniq = {}
    for _, t in ipairs(texts) do uniq[t] = true end
    local list = {}
    for t,_ in pairs(uniq) do table.insert(list, t) end
    if #list == 0 then return end

    for _, orig in ipairs(list) do
        if self._translationNonce ~= nonce then return end
        local key = orig .. "|" .. to
        local trans = cache[key]
        if not trans then
            trans = translate(orig, "en", to)
            if self._translationNonce ~= nonce then return end
            if not trans or trans == "" then
                trans = orig
            end
            cache[key] = trans
        end

        if instMapText[orig] then
            for _, inst in ipairs(instMapText[orig]) do
                pcall(function()
                    if self._translationNonce ~= nonce then return end
                    inst.Text = trans
                end)
            end
        end
        if instMapPlaceholder[orig] then
            for _, inst in ipairs(instMapPlaceholder[orig]) do
                pcall(function()
                    if self._translationNonce ~= nonce then return end
                    inst.PlaceholderText = trans
                end)
            end
        end
    end
end

Library._connections = Library._connections or {}

function Library:_trackConnection(conn)
    if not conn then return conn end
    self._connections = self._connections or {}
    table.insert(self._connections, conn)
    return conn
end

function Library:_connect(signal, fn)
    if not signal then return nil end
    local ok, conn = pcall(function() return signal:Connect(fn) end)
    if ok then
        return self:_trackConnection(conn)
    end
    return nil
end

function Library:_disconnectAllConnections()
    local conns = self._connections
    if type(conns) ~= "table" then return end
    for i = #conns, 1, -1 do
        local c = conns[i]
        conns[i] = nil
        if c then
            pcall(function()
                if typeof and typeof(c) == "RBXScriptConnection" then
                    c:Disconnect()
                elseif type(c) == "table" and type(c.Disconnect) == "function" then
                    c:Disconnect()
                end
            end)
        end
    end
end

function Library:_silentSet(control, value)
    if not (control and type(control) == "table" and type(control.Set) == "function") then return end
    local ok = pcall(function() control:Set(value, true) end)
    if ok then return end
    ok = pcall(function() control:Set(value, nil, true) end)
    if ok then return end
    pcall(function() control:Set(value) end)
end

function Library:Unload()
    if self._unloading then return end
    self._unloading = true
    if self._activeWindow and self._activeWindow._activeUsersFooter then self._activeWindow._activeUsersFooter:Destroy() end
    if self._snow then self._snow:Destroy() end
    if self._activeWindow and self._activeWindow._mascot then self._activeWindow._mascot:Destroy() end
    while self._globalChats and #self._globalChats > 0 do self._globalChats[#self._globalChats]:Destroy() end

    pcall(function()
        if self._openKeybindCtxClose and type(self._openKeybindCtxClose) == "function" then
            pcall(self._openKeybindCtxClose)
            self._openKeybindCtxClose = nil
        elseif Library and Library._openKeybindCtxClose and type(Library._openKeybindCtxClose) == "function" then
            pcall(Library._openKeybindCtxClose)
            Library._openKeybindCtxClose = nil
        end
    end)

    pcall(function()
        for _, c in pairs(self._controls or {}) do
            if type(c) == "table" then
                local handled = false

                if type(c.GetMode) == "function" and type(c.SetMode) == "function" then
                    local okMode, mode = pcall(function() return c:GetMode() end)
                    if okMode and mode == "Always" then
                        pcall(function() c:SetMode("Hold", true) end)
                    end
                end

                if type(c.SetToggle) == "function" then
                    pcall(function() c:SetToggle(false, false) end)
                    handled = true
                end

                if (not handled) and type(c.Get) == "function" and type(c.Set) == "function" then
                    local ok, cur = pcall(function() return c:Get() end)
                    if ok and type(cur) == "boolean" then
                        pcall(function() c:Set(false, false) end)
                    end
                end

                if type(c.Destroy) == "function" then
                    pcall(function() c:Destroy() end)
                end
            end
        end
    end)

    pcall(function()
        if self._rainbowBus and self._rainbowBus.conn then
            pcall(function() self._rainbowBus.conn:Disconnect() end)
            self._rainbowBus.conn = nil
        elseif Library and Library._rainbowBus and Library._rainbowBus.conn then
            pcall(function() Library._rainbowBus.conn:Disconnect() end)
            Library._rainbowBus.conn = nil
        end
        if self._rainbowBus and type(self._rainbowBus.listeners) == "table" then table.clear(self._rainbowBus.listeners) end
        if Library and Library._rainbowBus and type(Library._rainbowBus.listeners) == "table" then table.clear(Library._rainbowBus.listeners) end
    end)

    pcall(function()
        if Library._globalRGBSync then
            Library._globalRGBSync.active = false
            Library._globalRGBSync.leader = nil
            Library._globalRGBSync.color = nil
            Library._globalRGBSync.phase = nil
            Library._globalRGBSync.s = nil
            Library._globalRGBSync.v = nil
            if type(Library._globalRGBSync.listeners) == "table" then
                table.clear(Library._globalRGBSync.listeners)
            end
        end
        if Library._globalPulseSync then
            Library._globalPulseSync.active = false
            Library._globalPulseSync.leader = nil
            Library._globalPulseSync.color = nil
            Library._globalPulseSync.phase = nil
            Library._globalPulseSync.s = nil
            Library._globalPulseSync.baseV = nil
            if type(Library._globalPulseSync.listeners) == "table" then
                table.clear(Library._globalPulseSync.listeners)
            end
        end
        if Library._globalColorpickerModeSync then
            Library._globalColorpickerModeSync.locked = false
            if type(Library._globalColorpickerModeSync.listeners) == "table" then
                table.clear(Library._globalColorpickerModeSync.listeners)
            end
        end
    end)

    pcall(function() self:_disconnectAllConnections() end)

    pcall(function()
        for _, p in ipairs(self._3dPreviews or {}) do
            if type(p) == "table" and type(p.Destroy) == "function" then
                pcall(function() p:Destroy() end)
            end
        end
        self._3dPreviews = {}
    end)

    pcall(function()
        if self._keybindList and self._keybindList.Parent then self._keybindList:Destroy() end
    end)
    pcall(function()
        if self._radar and self._radar.Parent then self._radar:Destroy() end
    end)
    pcall(function()
        if self._rootGui and self._rootGui.Parent then self._rootGui:Destroy() end
    end)
    pcall(function()
        if self._singletonRoot and self._singletonRoot.Parent then self._singletonRoot:Destroy() end
    end)

    self._keybindList = nil
    self._keybindScrollFrame = nil
    self._keybindListVisible = false
    self._radar = nil
    self._radarFrame = nil
    self._radarViewport = nil
    self._radarVisible = false
    self._radarDots = {}
    self._keybinds = {}
    self._controls = {}
    self.Flags = {}
    self._searchEntries = {}
    self._windows = {}
    self._singletonRoot = nil
    self._rootGui = nil
    self._rootFrame = nil

    pcall(function()
        local reg = rawget(_G, "__DENDRITE_ACTIVE_LIBS")
        if type(reg) == "table" and self._screenGuiName and reg[self._screenGuiName] == self then
            reg[self._screenGuiName] = nil
        end
    end)

    self._unloaded = true
    self._unloading = false
end

Library._activeNotifications = {}
Library._activeTopNotifications = {}
Library._activeModalNotification = nil
do
    Library._watermark = nil
    Library._watermarkText = ""
    Library._watermarkVisible = true
    Library._watermarkTextColor = Color3.fromRGB(255, 255, 255) 
    Library._watermarkBackgroundColor = Theme.Bg
    Library._watermarkAccentColor = Theme.Accent
    Library._watermarkFont = Fonts.Medium
    Library._watermarkFontSize = 13
    Library._watermarkTransparency = 0
    
        Library._watermarkPosition = Library._watermarkPosition or {
        X = 1,
        XOffset = -260,
        Y = 0,
        YOffset = 10
    }
    
        local function createWatermark()
        if Library._watermark then
            pcall(function() Library._watermark:Destroy() end)
        end
        
                local libraryGui = nil
        for _, gui in pairs(CoreGui:GetChildren()) do
            if gui:IsA("ScreenGui") and gui.DisplayOrder == 999999 then
                libraryGui = gui
                break
            end
        end
        local watermarkGui = Create("ScreenGui", {
            Name = "Watermark",
            ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
            IgnoreGuiInset = true,
            ResetOnSpawn = false,
            DisplayOrder = 999998,
            Parent = libraryGui or CoreGui 
        })
        
            local textService = SRV("TextService")
        local tempTextSize = textService:GetTextSize(
            Library._watermarkText or "Watermark", 
            Library._watermarkFontSize, 
            Library._watermarkFont, 
            Vector2.new(math.huge, 30)
        )
        local frameWidth = math.max(tempTextSize.X + 20, 160)
        local watermarkFrame = Create("TextButton", {
            Name = "WatermarkFrame",
            BackgroundColor3 = Theme.Bg,
            AutoButtonColor = false,
            BorderSizePixel = 0,
            Size = UDim2.fromOffset(frameWidth, 30),
            Position = UDim2.new(
                Library._watermarkPosition.X, 
                Library._watermarkPosition.XOffset,
                Library._watermarkPosition.Y,
                Library._watermarkPosition.YOffset
            ),
            AnchorPoint = Vector2.new(0, 0),
            ZIndex = 1000,
            Text = "",
            Parent = watermarkGui
        })
        
        
        Create("UICorner", {CornerRadius = UDim.new(0, 4), Parent = watermarkFrame})
        
        
        local outerBorder = Create("UIStroke", {
            Color = Theme.Stroke,
            Thickness = 1.5,
            Transparency = 0.2,
            Parent = watermarkFrame
        })
        
        
        local accentBorder = Create("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, -2, 1, -2),
            Position = UDim2.fromOffset(1, 1),
            ZIndex = watermarkFrame.ZIndex + 1,
            Parent = watermarkFrame
        })
        Create("UICorner", {CornerRadius = UDim.new(0, 3), Parent = accentBorder})
        Create("UIStroke", {
            Color = Library._watermarkAccentColor,
            Thickness = 1,
            Transparency = 0.4,
            Parent = accentBorder
        })
        
        
        local innerFrame = Create("Frame", {
            BackgroundColor3 = Theme.Panel,
            BackgroundTransparency = 0.7,
            Size = UDim2.new(1, -6, 1, -6),
            Position = UDim2.fromOffset(3, 3),
            ZIndex = watermarkFrame.ZIndex + 2,
            Parent = watermarkFrame
        })
        Create("UICorner", {CornerRadius = UDim.new(0, 2), Parent = innerFrame})
        Create("UIStroke", {
            Color = Theme.Stroke,
            Thickness = 0.5,
            Transparency = 0.6,
            Parent = innerFrame
        })
        
        
        local watermarkLabel = Create("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, -12, 1, 0),
            Position = UDim2.fromOffset(6, 0),
            Text = Library._watermarkText,
            Font = Library._watermarkFont,
            TextSize = Library._watermarkFontSize,
            TextColor3 = Library._watermarkTextColor,
            TextTransparency = Library._watermarkTransparency,
            TextXAlignment = Enum.TextXAlignment.Center,
            TextYAlignment = Enum.TextYAlignment.Center,
            TextScaled = false,
            TextWrapped = false,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = watermarkFrame.ZIndex + 10,
            Parent = watermarkFrame,
            TextStrokeTransparency = 0.8,
            TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        })
        pcall(function() watermarkLabel:SetAttribute("DendriteNoTranslate", true) end)
        
        
        local function updateSize()
            local textService = SRV("TextService")
            local useFont = watermarkLabel.Font or Library._watermarkFont
            local useSize = watermarkLabel.TextSize or Library._watermarkFontSize
            local textSize = textService:GetTextSize(
                watermarkLabel.Text,
                useSize,
                useFont,
                Vector2.new(math.huge, 30)
            )
            local newWidth = math.max(textSize.X + 20, 160) 
            
            
            watermarkFrame.Size = UDim2.fromOffset(newWidth, 30)
            
            
            if Library._watermarkPosition.X == 1 and Library._watermarkPosition.XOffset < 0 then
                Library._watermarkPosition.XOffset = -(newWidth + 10)
                watermarkFrame.Position = UDim2.new(
                    Library._watermarkPosition.X,
                    Library._watermarkPosition.XOffset,
                    Library._watermarkPosition.Y,
                    Library._watermarkPosition.YOffset
                )
            end
        end
        
        
        local function savePosition()
            Library._watermarkPosition = {
                X = watermarkFrame.Position.X.Scale,
                XOffset = watermarkFrame.Position.X.Offset,
                Y = watermarkFrame.Position.Y.Scale,
                YOffset = watermarkFrame.Position.Y.Offset
            }
        end
        
        
        local function updateText(text)
            watermarkLabel.Text = text or ""
            updateSize()
        end
        
        local function updateTextColor(color)
            T(watermarkLabel, 0.15, {TextColor3 = color}):Play()
        end
        
        local function updateAccentColor(color)
            if accentBorder:FindFirstChild("UIStroke") then
                T(accentBorder.UIStroke, 0.15, {Color = color}):Play()
            end
        end
        
        
        local dragging = false
        local dragStart = Vector2.new(0, 0)
        local frameStart = Vector2.new(0, 0)
        local dragOffset = Vector2.new(0, 0)
        
                local function getMouseGuiPos(input)
            local pos
            if input and input.UserInputType == Enum.UserInputType.Touch then
                pos = Vector2.new(input.Position.X, input.Position.Y)
            else
                pos = UserInputService:GetMouseLocation()
                local ok, inset = pcall(function()
                    return SRV("GuiService"):GetGuiInset()
                end)
                if ok and typeof(inset) == "Vector2" then
                    pos = Vector2.new(pos.X, pos.Y - inset.Y)
                end
            end
            return pos
        end
        
        watermarkFrame.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                
                                dragStart = getMouseGuiPos(input)
                frameStart = Vector2.new(watermarkFrame.AbsolutePosition.X, watermarkFrame.AbsolutePosition.Y)
                dragOffset = dragStart - frameStart
                
                T(outerBorder, 0.1, {Color = Library._watermarkAccentColor, Thickness = 2}):Play()
                if accentBorder:FindFirstChild("UIStroke") then
                    T(accentBorder.UIStroke, 0.1, {Transparency = 0.2}):Play()
                end
            end
        end)
        
        Library:_connect(UserInputService.InputChanged, function(input)
            if not dragging then return end
            
            local currentPos
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                currentPos = getMouseGuiPos(input)
            else
                return
            end
            
                        local parentAbs = Vector2.new(0, 0)
            if watermarkFrame.Parent and watermarkFrame.Parent.AbsolutePosition then
                parentAbs = Vector2.new(watermarkFrame.Parent.AbsolutePosition.X, watermarkFrame.Parent.AbsolutePosition.Y)
            end
            local relX = currentPos.X - parentAbs.X
            local relY = currentPos.Y - parentAbs.Y
            local newX = relX - dragOffset.X
            local newY = relY - dragOffset.Y
            
            local containerW, containerH = 0, 0
            if watermarkFrame.Parent and watermarkFrame.Parent.AbsoluteSize then
                containerW = watermarkFrame.Parent.AbsoluteSize.X
                containerH = watermarkFrame.Parent.AbsoluteSize.Y
            else
                local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
                containerW, containerH = vp.X, vp.Y
            end
            local frameSize = watermarkFrame.AbsoluteSize
            newX = math.clamp(newX, 0, math.max(0, containerW - frameSize.X))
            newY = math.clamp(newY, 0, math.max(0, containerH - frameSize.Y))
            
            watermarkFrame.Position = UDim2.fromOffset(newX, newY)
        end)

        Library:_connect(UserInputService.InputEnded, function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                if dragging then
                    dragging = false
                    
                    
                    savePosition()
                    
                    
                    T(outerBorder, 0.15, {Color = Theme.Stroke, Thickness = 1.5}):Play()
                    if accentBorder:FindFirstChild("UIStroke") then
                        T(accentBorder.UIStroke, 0.15, {Transparency = 0.4}):Play()
                    end
                end
            end
            
            task.spawn(function()
                task.wait(0.08)
                pcall(function()
                    
                    if lib and lib.window and lib.window.size then
                        local s = deserialize(lib.window.size) or lib.window.size
                        if s and root then pcall(function() root.Size = s end) end
                    end
                    if lib and lib.window and lib.window.position then
                        local p = deserialize(lib.window.position) or lib.window.position
                        if p and root then pcall(function() root.Position = p end) end
                    end
                    
                    if lib and lib.keybindList then
                        
                        if type(lib.keybindList) == 'table' and lib.keybindList.size then
                            local ks = deserialize(lib.keybindList.size) or lib.keybindList.size
                            if ks and Library and Library._keybindList and Library._keybindList.Parent then
                                local mf = Library._keybindList:FindFirstChild("MainFrame")
                                if mf then
                                    if typeof and typeof(ks) == 'UDim2' then mf.Size = ks end
                                    if type(ks) == 'table' and ks.X and ks.Y then mf.Size = UDim2.new(ks.X or 0, ks.XOffset or 0, ks.Y or 0, ks.YOffset or 0) end
                                end
                            end
                        end
                        
                        local posSrc = nil
                        if type(lib.keybindList) == 'table' and lib.keybindList.position then posSrc = lib.keybindList.position else posSrc = lib.keybindList end
                        local kp = deserialize(posSrc) or posSrc
                        if kp and Library and Library._keybindList and Library._keybindList.Parent then
                            local mf = Library._keybindList:FindFirstChild("MainFrame")
                            local kpTable = kp
                            if typeof and typeof(kp) == 'UDim2' then kpTable = { X = kp.X.Scale, XOffset = kp.X.Offset, Y = kp.Y.Scale, YOffset = kp.Y.Offset } end
                            if mf and kpTable then mf.Position = UDim2.new(kpTable.X or 0, kpTable.XOffset or 0, kpTable.Y or 0, kpTable.YOffset or 0) end
                        end
                    end
                    
                    if lib and lib.watermark then
                        local wp = deserialize(lib.watermark) or lib.watermark
                        if wp then
                            local wpTable = wp
                            if typeof and typeof(wp) == 'UDim2' then wpTable = { X = wp.X.Scale, XOffset = wp.X.Offset, Y = wp.Y.Scale, YOffset = wp.Y.Offset } end
                            pcall(function() Library:SetWatermarkPosition(wpTable) end)
                        end
                    end
                    
                    if lib and lib.mobileToggle then
                        local mp = deserialize(lib.mobileToggle) or lib.mobileToggle
                        if mp then
                            local mpTable = mp
                            if typeof and typeof(mp) == 'UDim2' then mpTable = { X = mp.X.Scale, XOffset = mp.X.Offset, Y = mp.Y.Scale, YOffset = mp.Y.Offset } end
                            Library._mobileTogglePosition = mpTable
                            pcall(function()
                                local cont = RootGui and RootGui:FindFirstChild("MobileToggleContainer")
                                if cont then cont.Position = UDim2.new(mpTable.X or 0, mpTable.XOffset or 0, mpTable.Y or 0, mpTable.YOffset or 0) end
                            end)
                        end
                    end
                end)
            end)
        end)
        
            if not (UserInputService.TouchEnabled and not UserInputService.MouseEnabled) then
                watermarkFrame.MouseEnter:Connect(function()
                    if not dragging then
                        T(outerBorder, 0.15, {Transparency = 0.1}):Play()
                        if accentBorder:FindFirstChild("UIStroke") then
                            T(accentBorder.UIStroke, 0.15, {Transparency = 0.3}):Play()
                        end
                        T(innerFrame, 0.15, {BackgroundTransparency = 0.5}):Play()
                    end
                end)            watermarkFrame.MouseLeave:Connect(function()
                if not dragging then
                    T(outerBorder, 0.15, {Transparency = 0.2}):Play()
                    if accentBorder:FindFirstChild("UIStroke") then
                        T(accentBorder.UIStroke, 0.15, {Transparency = 0.4}):Play()
                    end
                    T(innerFrame, 0.15, {BackgroundTransparency = 0.7}):Play()
                end
            end)
        end
        
                Library._watermark = watermarkGui
        Library._watermarkFrame = watermarkFrame
        Library._watermarkLabel = watermarkLabel
        Library._outerBorder = outerBorder
        Library._accentBorder = accentBorder
        Library._innerFrame = innerFrame
        Library._saveWatermarkPosition = savePosition
        Library._updateWatermarkText = updateText
        Library._updateWatermarkTextColor = updateTextColor
        Library._updateWatermarkAccentColor = updateAccentColor
        Library._updateWatermarkSize = updateSize
        
        updateText(Library._watermarkText)
        updateTextColor(Library._watermarkTextColor)
        updateAccentColor(Library._watermarkAccentColor)
        updateSize()
        
        watermarkGui.Enabled = Library._watermarkVisible
        
        return watermarkGui
    end
    
        function Library:SetWatermark(text)
        self._watermarkText = tostring(text or "")
        
        if not self._watermark or not self._watermark.Parent then
            createWatermark()
        end
        
        if self._updateWatermarkText then
            self._updateWatermarkText(self._watermarkText)
        end
    end
    
    function Library:SetWatermarkVisibility(visible)
        self._watermarkVisible = (visible == true)
        
                if self._watermarkVisible then
            if not self._watermark or not self._watermark.Parent then
                createWatermark()
            else
                self._watermark.Enabled = true
            end
        else
            if self._watermark and self._watermark.Parent then
                self._watermark.Enabled = false
            end
        end
    end
    
    function Library:GetWatermarkVisibility()
        return self._watermarkVisible
    end
    
        function Library:_updateNotificationPositions()
        local baseScaleY
        local baseOffsetY
        if self._watermarkFrame and self._watermarkFrame.Parent then
            baseScaleY = self._watermarkFrame.Position.Y.Scale
            baseOffsetY = self._watermarkFrame.Position.Y.Offset
        else
            baseScaleY = (self._watermarkPosition and self._watermarkPosition.Y) or 0
            baseOffsetY = (self._watermarkPosition and self._watermarkPosition.YOffset) or 10
        end

        local gap = 5
        local currentY = baseOffsetY
        for _, entry in ipairs(self._activeNotifications) do
            if entry and entry.gui and entry.gui.Parent and entry.frame then
                local frame = entry.frame
                T(frame, 0.2, {
                    Position = UDim2.new(1, -10, baseScaleY, currentY)
                }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out):Play()
                currentY = currentY + (entry.height or frame.AbsoluteSize.Y) + gap
            end
        end
    end

        function Library:_updateTopNotificationPositions()
        local baseY = 10
        local gap = 5
        local currentY = baseY
        for i, entry in ipairs(self._activeTopNotifications) do
            if entry and entry.gui and entry.gui.Parent and entry.frame then
                local frame = entry.frame
                T(frame, 0.2, {
                    Position = UDim2.new(0.5, 0, frame.Position.Y.Scale, currentY)
                }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out):Play()
                currentY = currentY + (entry.height or frame.AbsoluteSize.Y) + gap
            end
        end
    end
    
    
    function Library:GetWatermarkPosition()
        return self._watermarkPosition
    end
    
    
    function Library:SetWatermarkPosition(position)
        if position and type(position) == "table" then
            self._watermarkPosition = {
                X = position.X or 1,
                XOffset = position.XOffset or -260,
                Y = position.Y or 0,
                YOffset = position.YOffset or 10
            }
            
            
            if self._watermarkFrame then
                local newp = UDim2.new(
                    self._watermarkPosition.X,
                    self._watermarkPosition.XOffset,
                    self._watermarkPosition.Y,
                    self._watermarkPosition.YOffset
                )
                self._watermarkFrame.Position = newp
            end
        end
    end
    
    
    function Library:SetWatermarkTextColor(color)
        self._watermarkTextColor = color or Color3.fromRGB(255, 255, 255)
        if self._updateWatermarkTextColor then
            self._updateWatermarkTextColor(self._watermarkTextColor)
        end
    end
    
    function Library:SetWatermarkAccentColor(color)
        self._watermarkAccentColor = color or Theme.Accent
        if self._updateWatermarkAccentColor then
            self._updateWatermarkAccentColor(self._watermarkAccentColor)
        end
    end
    
    function Library:SetWatermarkBackgroundColor(color)
        self._watermarkBackgroundColor = color or Theme.Bg
        if self._updateWatermarkBackgroundColor then
            self._updateWatermarkBackgroundColor(self._watermarkBackgroundColor)
        end
    end
    
    function Library:SetWatermarkFont(font, size)
        self._watermarkFont = font or Fonts.Medium
        self._watermarkFontSize = size or 13
        
        if self._watermarkLabel then
            self._watermarkLabel.Font = self._watermarkFont
            self._watermarkLabel.TextSize = self._watermarkFontSize
            if self._textShadow then
                self._textShadow.Font = self._watermarkFont
                self._textShadow.TextSize = self._watermarkFontSize
            end
            
            if self._updateWatermarkText then
                self._updateWatermarkText(self._watermarkText)
            end
        end
    end
    
    function Library:SetWatermarkTransparency(transparency)
        self._watermarkTransparency = math.clamp(transparency or 0, 0, 1)
        if self._watermarkLabel then
            T(self._watermarkLabel, 0.2, {TextTransparency = self._watermarkTransparency}):Play()
        end
    end
    
    
    function Library:GetWatermarkTextColor()
        return self._watermarkTextColor
    end
    
    function Library:GetWatermarkAccentColor()
        return self._watermarkAccentColor
    end
    
    function Library:GetWatermarkBackgroundColor()
        return self._watermarkBackgroundColor
    end
end

function Library:Notification(text, notifyType, timer)
        text = tostring(text or "")
        notifyType = tonumber(notifyType) or 1
        timer = tonumber(timer) or 4

        self._notificationDedupe = self._notificationDedupe or {}
        do
            local now = os.clock()
            local keyText = (#text > 240) and (text:sub(1, 240) .. "…") or text
            local dedupeKey = tostring(notifyType) .. "|" .. tostring(timer) .. "|" .. keyText
            local last = self._notificationDedupe[dedupeKey]
            if last and (now - (last.t or 0)) < 0.15 then
                if last.gui and last.gui.Parent then
                    return last.gui
                end
                return nil
            end
            self._notificationDedupe[dedupeKey] = { t = now }
        end
        
        local parentGui = nil
        if self._watermark and self._watermark.Parent then
            parentGui = self._watermark.Parent
        else
            
            for _, gui in pairs(CoreGui:GetChildren()) do
                if gui:IsA("ScreenGui") and gui.DisplayOrder == 999999 then
                    parentGui = gui
                    break
                end
            end
        end
        if not parentGui then parentGui = CoreGui end

            if notifyType == 1 then
            
            
            
            local slideOffset = tonumber(self._notificationSlideOffset) or 15 

            
            local notifFont = Fonts.Medium
            local notifTextSize = 14
            local maxWidth = 400 
            local minWidth = (self._watermarkFrame and self._watermarkFrame.AbsoluteSize.X) or 160
            local padding = 24 
            
            
            local textSize = TextService:GetTextSize(text, notifTextSize, notifFont, Vector2.new(maxWidth - padding, math.huge))
            
            
            local notifWidth = math.max(minWidth, math.min(textSize.X + padding, maxWidth))
            local notifHeight = math.max(36, textSize.Y + 20) 

            local notifGui = Create("ScreenGui", {Name = "LibraryNotification", ZIndexBehavior = Enum.ZIndexBehavior.Sibling, ResetOnSpawn = false, Parent = parentGui})
            do
                local keyText = (#text > 240) and (text:sub(1, 240) .. "…") or text
                local dedupeKey = tostring(notifyType) .. "|" .. tostring(timer) .. "|" .. keyText
                if self._notificationDedupe and self._notificationDedupe[dedupeKey] then
                    self._notificationDedupe[dedupeKey].gui = notifGui
                end
            end
            local finalScaleX, finalOffsetX, finalScaleY, finalOffsetY
            finalScaleX = 1
            finalOffsetX = -10 
            
            
            if self._watermarkFrame and self._watermarkFrame.Parent then
                finalScaleY = self._watermarkFrame.Position.Y.Scale
                finalOffsetY = self._watermarkFrame.Position.Y.Offset
            else
                finalScaleY = (self._watermarkPosition and self._watermarkPosition.Y) or 0
                finalOffsetY = (self._watermarkPosition and self._watermarkPosition.YOffset) or 10
            end
            
            
            local gap = 5
            local currentOffset = finalOffsetY
            for _, entry in ipairs(self._activeNotifications) do
                if entry and entry.gui and entry.gui.Parent then
                    currentOffset = currentOffset + (entry.height or 36) + gap
                end
            end
            finalOffsetY = currentOffset

            local frame = Create("Frame", {
                Name = "NotifFrame",
                Size = UDim2.fromOffset(math.floor(notifWidth), math.floor(notifHeight)),
                AnchorPoint = Vector2.new(1, 0),
                
                Position = UDim2.new(finalScaleX, (finalOffsetX + slideOffset), finalScaleY, finalOffsetY),
                BackgroundColor3 = Theme.Bg,
                BorderSizePixel = 0,
                ZIndex = 2000,
                Parent = notifGui,
                ClipsDescendants = true
            })
            
            Create("UIStroke", {Color = (Library._watermarkAccentColor or Theme.Accent), Thickness = 1, Transparency = 0.2, Parent = frame})
            Create("UICorner", {CornerRadius = UDim.new(0,6), Parent = frame})
            Create("UIStroke", {Color = Theme.Stroke, Thickness = 1, Transparency = 0.4, Parent = frame})
            local inner = Create("Frame", {BackgroundColor3 = Theme.Panel, BackgroundTransparency = 0.6, Size = UDim2.new(1, -6, 1, -6), Position = UDim2.fromOffset(3,3), Parent = frame})
            Create("UICorner", {CornerRadius = UDim.new(0,5), Parent = inner})
            local label = Create("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, -18, 1, 0),
                Position = UDim2.fromOffset(9,0),
                Text = text,
                Font = Fonts.Medium,
                TextSize = notifTextSize,
                TextColor3 = Library._watermarkTextColor or Theme.Text,
                
                TextXAlignment = Enum.TextXAlignment.Center,
                TextYAlignment = Enum.TextYAlignment.Center,
                TextWrapped = true,
                TextTruncate = Enum.TextTruncate.None,
                Parent = inner
            })

            
            frame.Position = UDim2.new(finalScaleX, (finalOffsetX + slideOffset), finalScaleY, finalOffsetY)
            
            T(frame, 0.25, {Position = UDim2.new(finalScaleX, finalOffsetX, finalScaleY, finalOffsetY)}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out):Play()

            
            table.insert(self._activeNotifications, { gui = notifGui, frame = frame, height = notifHeight })
            
            
            task.spawn(function()
                task.wait(math.max(0.1,timer))
                pcall(function()
                    
                    for i, entry in pairs(self._activeNotifications) do
                        if entry and entry.gui == notifGui then
                            table.remove(self._activeNotifications, i)
                            break
                        end
                    end
                    
                    
                    T(frame, 0.2, {
                        Position = UDim2.new(finalScaleX, (finalOffsetX + slideOffset), finalScaleY, finalOffsetY),
                        BackgroundTransparency = 1
                    }, Enum.EasingStyle.Quad, Enum.EasingDirection.In):Play()
                    task.wait(0.22)
                    if notifGui and notifGui.Parent then notifGui:Destroy() end
                    
                    
                    task.spawn(function()
                        self:_updateNotificationPositions()
                    end)
                end)
            end)

            return notifGui
        elseif notifyType == 3 then
            
            local slideOffset = tonumber(self._notificationSlideOffset) or 15
            local notifFont = Fonts.Medium
            local notifTextSize = 14
            local maxWidth = 600
            local minWidth = 180
            local padding = 24
            local textSize = TextService:GetTextSize(text, notifTextSize, notifFont, Vector2.new(maxWidth - padding, math.huge))
            local notifWidth = math.max(minWidth, math.min(textSize.X + padding, maxWidth))
            local notifHeight = math.max(36, textSize.Y + 20)

            local notifGui = Create("ScreenGui", {Name = "LibraryNotificationTop", ZIndexBehavior = Enum.ZIndexBehavior.Sibling, ResetOnSpawn = false, Parent = parentGui})
            do
                local keyText = (#text > 240) and (text:sub(1, 240) .. "…") or text
                local dedupeKey = tostring(notifyType) .. "|" .. tostring(timer) .. "|" .. keyText
                if self._notificationDedupe and self._notificationDedupe[dedupeKey] then
                    self._notificationDedupe[dedupeKey].gui = notifGui
                end
            end

            
            local gap = 5
            local finalOffsetY = 10
            for _, entry in ipairs(self._activeTopNotifications) do
                if entry and entry.gui and entry.gui.Parent then
                    finalOffsetY = finalOffsetY + (entry.height or 36) + gap
                end
            end

            local frame = Create("Frame", {
                Name = "NotifFrame",
                Size = UDim2.fromOffset(math.floor(notifWidth), math.floor(notifHeight)),
                AnchorPoint = Vector2.new(0.5, 0),
                Position = UDim2.new(0.5, 0, 0, finalOffsetY - slideOffset),
                BackgroundColor3 = Theme.Bg,
                BorderSizePixel = 0,
                ZIndex = 2000,
                Parent = notifGui,
                ClipsDescendants = true
            })
            Create("UIStroke", {Color = (Library._watermarkAccentColor or Theme.Accent), Thickness = 1, Transparency = 0.2, Parent = frame})
            Create("UICorner", {CornerRadius = UDim.new(0,6), Parent = frame})
            Create("UIStroke", {Color = Theme.Stroke, Thickness = 1, Transparency = 0.4, Parent = frame})
            local inner = Create("Frame", {BackgroundColor3 = Theme.Panel, BackgroundTransparency = 0.6, Size = UDim2.new(1, -6, 1, -6), Position = UDim2.fromOffset(3,3), Parent = frame})
            Create("UICorner", {CornerRadius = UDim.new(0,5), Parent = inner})
            local label = Create("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, -18, 1, 0),
                Position = UDim2.fromOffset(9,0),
                Text = text,
                Font = Fonts.Medium,
                TextSize = notifTextSize,
                TextColor3 = Library._watermarkTextColor or Theme.Text,
                TextXAlignment = Enum.TextXAlignment.Center,
                TextYAlignment = Enum.TextYAlignment.Center,
                TextWrapped = true,
                TextTruncate = Enum.TextTruncate.None,
                Parent = inner
            })

            
            T(frame, 0.25, {Position = UDim2.new(0.5, 0, 0, finalOffsetY)}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out):Play()

            
            table.insert(self._activeTopNotifications, { gui = notifGui, frame = frame, height = notifHeight })

            
            task.spawn(function()
                task.wait(math.max(0.1, timer))
                pcall(function()
                    for i, entry in pairs(self._activeTopNotifications) do
                        if entry and entry.gui == notifGui then
                            table.remove(self._activeTopNotifications, i)
                            break
                        end
                    end
                    
                    T(frame, 0.2, {
                        Position = UDim2.new(0.5, 0, 0, finalOffsetY - slideOffset),
                        BackgroundTransparency = 1
                    }, Enum.EasingStyle.Quad, Enum.EasingDirection.In):Play()
                    task.wait(0.22)
                    if notifGui and notifGui.Parent then notifGui:Destroy() end
                    task.spawn(function() self:_updateTopNotificationPositions() end)
                end)
            end)

            return notifGui
        else
            
            if self._activeModalNotification then
                pcall(function() 
                    if self._activeModalNotification.Parent then
                        self._activeModalNotification:Destroy()
                    end
                end)
            end
            
            
            local mainFrame = self._singletonRoot
            if not mainFrame or not mainFrame.Parent then
                
                if self._activeWindow and self._activeWindow._globalSearchPopup and self._activeWindow._globalSearchPopup.Parent then
                    mainFrame = self._activeWindow._globalSearchPopup.Parent.Parent 
                end
            end
            if not mainFrame or not mainFrame.Parent then
                
                mainFrame = nil
            end

            
            local modalGui = nil
            local modalFrame
            if mainFrame and mainFrame.Parent then
                
                modalFrame = Create("Frame", {
                    Name = "ModalNotification",
                    BackgroundTransparency = 0.2,
                    BackgroundColor3 = Theme.Bg,
                    Size = UDim2.fromOffset(320, 120),
                    Position = UDim2.fromScale(0.5, 0.5),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    ZIndex = 9999,
                    Parent = mainFrame
                })
            else
                
                local screenDisplayOrder = 1000000
                modalGui = Create("ScreenGui", {
                    Name = "LibraryModalGui",
                    DisplayOrder = screenDisplayOrder,
                    IgnoreGuiInset = true,
                    ResetOnSpawn = false,
                    Parent = CoreGui
                })
                modalFrame = Create("Frame", {
                    Name = "ModalNotification",
                    BackgroundTransparency = 0.2,
                    BackgroundColor3 = Theme.Bg,
                    Size = UDim2.fromOffset(320, 120),
                    Position = UDim2.fromScale(0.5, 0.5),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Parent = modalGui
                })
            end
            
            
            Create("UIStroke", {
                Color = Theme.Accent,
                Thickness = 1.5,
                Transparency = 0.2,
                Parent = modalFrame
            })
            
            
            Create("UICorner", {
                CornerRadius = UDim.new(0, 4),
                Parent = modalFrame
            })
            
            
            local innerPanel = Create("Frame", {
                Name = "InnerPanel",
                BackgroundColor3 = Theme.Panel,
                BackgroundTransparency = 0.3,
                Size = UDim2.new(1, -8, 1, -8),
                Position = UDim2.fromOffset(4, 4),
                Parent = modalFrame
            })
            
            Create("UICorner", {
                CornerRadius = UDim.new(0, 3),
                Parent = innerPanel
            })
            
            Create("UIStroke", {
                Color = Theme.Stroke,
                Thickness = 1,
                Transparency = 0.5,
                Parent = innerPanel
            })
            
            
            local textLabel = Create("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, -24, 1, -50),
                Position = UDim2.fromOffset(12, 12),
                Text = text,
                TextColor3 = Theme.Text,
                TextSize = 14,
                Font = Fonts.Medium,
                TextWrapped = true,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
                Parent = innerPanel
            })
            
            
            local btn = Create("TextButton", {
                Name = "OkButton",
                Size = UDim2.fromOffset(80, 28),
                Position = UDim2.new(1, -92, 1, -40),
                BackgroundColor3 = Theme.Button,
                Text = "OK",
                TextColor3 = Theme.Text,
                TextSize = 13,
                Font = Fonts.Medium,
                Parent = innerPanel
            })
            
            Create("UICorner", {
                CornerRadius = UDim.new(0, 3),
                Parent = btn
            })
            
            Create("UIStroke", {
                Color = Theme.Stroke,
                Thickness = 1,
                Transparency = 0.5,
                Parent = btn
            })
            
            
            btn.MouseEnter:Connect(function()
                T(btn, 0.15, {BackgroundColor3 = Theme.Hover}):Play()
            end)
            
            btn.MouseLeave:Connect(function()
                T(btn, 0.15, {BackgroundColor3 = Theme.Button}):Play()
            end)
            
            
            modalFrame.Size = UDim2.fromOffset(0, 0)
            T(modalFrame, 0.3, {Size = UDim2.fromOffset(320, 120)}, Enum.EasingStyle.Back, Enum.EasingDirection.Out):Play()
            
            
            local closed = false

                        local function safeTween(inst, time, props, style, dir)
                if not inst or not props or type(props) ~= "table" then return end
                local valid = {}
                for k, v in pairs(props) do
                    local ok = pcall(function()
                        local _ = inst[k]
                    end)
                    if ok then valid[k] = v end
                end
                if not next(valid) then return end
                style = style or Enum.EasingStyle.Quad
                dir = dir or Enum.EasingDirection.Out
                local tw = TweenService:Create(inst, TweenInfo.new(time, style, dir), valid)
                tw:Play()
                return tw
            end

            local function closeModal()
                if closed then return end
                closed = true

                
                safeTween(textLabel, 0.18, {TextTransparency = 1})
                safeTween(btn, 0.18, {TextTransparency = 1, BackgroundTransparency = 1})
                safeTween(innerPanel, 0.18, {BackgroundTransparency = 1})

                
                task.delay(0.12, function()
                    if not modalFrame or not modalFrame.Parent then
                        
                        if modalGui and modalGui.Parent then modalGui:Destroy() elseif modalFrame and modalFrame.Parent then modalFrame:Destroy() end
                        return
                    end

                    local absW = modalFrame.AbsoluteSize.X or 320
                    local absH = modalFrame.AbsoluteSize.Y or 120
                    local targetW = math.max(0, math.floor(absW * 0.85))
                    local targetH = math.max(0, math.floor(absH * 0.85))

                    local tweenProps = {
                        Size = UDim2.fromOffset(targetW, targetH),
                        BackgroundTransparency = 1,
                        Position = UDim2.new(modalFrame.Position.X.Scale, modalFrame.Position.X.Offset, modalFrame.Position.Y.Scale, modalFrame.Position.Y.Offset + 16)
                    }

                    local t = TweenService:Create(modalFrame, TweenInfo.new(0.26, Enum.EasingStyle.Quad, Enum.EasingDirection.In), tweenProps)
                    t.Completed:Connect(function()
                        if modalGui and modalGui.Parent then
                            modalGui:Destroy()
                        else
                            if modalFrame and modalFrame.Parent then modalFrame:Destroy() end
                        end
                    end)
                    t:Play()
                end)
            end

            
            btn.MouseButton1Click:Connect(closeModal)
            
            
            task.spawn(function()
                task.wait(math.max(0.1, timer))
                if not closed then
                    closeModal()
                end
            end)

            
            self._activeModalNotification = modalGui and modalGui or modalFrame

            
            return self._activeModalNotification
        end
    end


do
    Library._keybindList = nil
    Library._keybindListVisible = false
    Library._keybinds = {}
    Library._keybindListTransparency = 0 
    
    
    function Library:InitializeKeybindList()
        self._keybinds = {}
        self._keybindList = nil
        self._keybindListVisible = false
        self._keybindScrollFrame = nil
        self._keybindListTransparency = 0
    end
    
    
    function Library:_createKeybindEntry(keybindData, layoutOrder)
        local entry = Create("Frame", {
            Name = "KeybindEntry",
            Size = UDim2.new(1, 0, 0, 32),
            BackgroundColor3 = Theme.Panel,
            BackgroundTransparency = self._keybindListTransparency or 0,
            BorderSizePixel = 0,
            LayoutOrder = layoutOrder,
            Parent = self._keybindScrollFrame
        })
        
        Create("UICorner", {CornerRadius = UDim.new(0, 6), Parent = entry})
        Create("UIStroke", {
            Color = Theme.Stroke,
            Thickness = 1,
            Transparency = 0.4,
            Parent = entry
        })
        
        
        local nameLabel = Create("TextLabel", {
            Name = "NameLabel",
            Size = UDim2.new(0.4, -8, 1, 0),
            Position = UDim2.fromOffset(12, 0),
            BackgroundTransparency = 1,
            Text = keybindData.name,
            TextColor3 = Theme.Text,
            TextSize = 12,
            Font = Fonts.Medium,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = entry
        })
        
        
        local keyContainer = Create("Frame", {
            Name = "KeyContainer",
            Size = UDim2.new(0, 45, 0, 20),
            Position = UDim2.new(0.4, 5, 0.5, -10),
            BackgroundColor3 = Theme.Bg,
            BackgroundTransparency = math.clamp((self._keybindListTransparency or 0) * 0.8, 0, 1),
            BorderSizePixel = 0,
            Parent = entry
        })
        
        Create("UICorner", {CornerRadius = UDim.new(0, 4), Parent = keyContainer})
        Create("UIStroke", {
            Color = Theme.Accent,
            Thickness = 1,
            Transparency = 0.3,
            Parent = keyContainer
        })
        
        local function formatKeyShortcut(key)
            return Library.FormatKeyName(key)
        end
        local keyLabel = Create("TextLabel", {
            Name = "KeyLabel",
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Text = formatKeyShortcut(keybindData.key),
            TextColor3 = Theme.Accent,
            TextSize = 10,
            Font = Fonts.Bold,
            TextXAlignment = Enum.TextXAlignment.Center,
            Parent = keyContainer
        })
        
        
        
        local isActive = keybindData.active and true or false
        
        local statusColor = isActive and Theme.Good or Theme.Bad
        local statusText = isActive and "ON" or "OFF"
        
        local statusContainer = Create("Frame", {
            Name = "StatusContainer",
            Size = UDim2.new(0, 32, 0, 18),
            Position = UDim2.new(1, -38, 0.5, -9),
            BackgroundColor3 = statusColor,
            BorderSizePixel = 0,
            Parent = entry
        })
        
        Create("UICorner", {CornerRadius = UDim.new(0, 3), Parent = statusContainer})
        
        local statusLabel = Create("TextLabel", {
            Name = "StatusLabel",
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Text = statusText,
            TextColor3 = Color3.fromRGB(255, 255, 255),
            TextSize = 9,
            Font = Fonts.Bold,
            TextXAlignment = Enum.TextXAlignment.Center,
            Parent = statusContainer
        })

        
        pcall(function()
            local textService = SRV("TextService")
            local textSize = textService:GetTextSize(keyLabel.Text or "", 10, Fonts.Bold, Vector2.new(math.huge, 20))
            local entryWidth = entry.AbsoluteSize and entry.AbsoluteSize.X or 240
            
            local maxAllowed = math.floor(entryWidth * 0.5)
            local desired = math.ceil(textSize.X + 16)
            local finalW = math.max(60, math.min(desired, math.max(60, maxAllowed)))
            keyContainer.Size = UDim2.fromOffset(finalW, 20)
        end)
        
        
        
        

        return entry
    end

    
    function Library:_applyKeybindListTransparency(alpha, tweenTime)
        self._keybindListTransparency = math.clamp(tonumber(alpha) or 0, 0, 1)
        local tt = tonumber(tweenTime) or 0.15
        if not self._keybindList then return end

        local bgId = tostring(self._bgImageId or "")
        local bgWant = (self._bgImageEnabled == true) and (bgId ~= "" and bgId ~= "0")
        local bgAlpha = bgWant and 1 or self._keybindListTransparency

        local mainFrame = self._keybindList:FindFirstChild("MainFrame")
        if mainFrame then
            T(mainFrame, tt, {BackgroundTransparency = bgAlpha}):Play()

            if bgWant then
                local img = mainFrame:FindFirstChild("DendriteBackgroundImage")
                if img and img:IsA("ImageLabel") then
                    pcall(function()
                        img:SetAttribute("DendriteBgImgT", self._keybindListTransparency)
                        img.ImageTransparency = self._keybindListTransparency
                    end)
                end
            end
            
            local titleBar = mainFrame:FindFirstChild("TitleBar")
            if titleBar then
                T(titleBar, tt, {BackgroundTransparency = bgAlpha}):Play()
            end
        end
        
        if self._keybindScrollFrame then
            for _, child in ipairs(self._keybindScrollFrame:GetChildren()) do
                if child:IsA("Frame") and child.Name == "KeybindEntry" then
                    T(child, tt, {BackgroundTransparency = bgAlpha}):Play()
                    local keyContainer = child:FindFirstChild("KeyContainer")
                    if keyContainer then
                        if bgWant then
                            T(keyContainer, tt, {BackgroundTransparency = 1}):Play()
                        else
                            T(keyContainer, tt, {BackgroundTransparency = math.clamp(self._keybindListTransparency * 0.8, 0, 1)}):Play()
                        end
                    end
                end
            end
        end
    end

    function Library:SetKeybindListTransparency(alpha, tweenTime)
        self:_applyKeybindListTransparency(alpha, tweenTime)
    end

    function Library:GetKeybindListTransparency()
        return self._keybindListTransparency or 0
    end
    
    function Library:ResetKeybindListTransparency(tweenTime)
        self:_applyKeybindListTransparency(0, tweenTime)
    end
    
    
    function Library:_updateKeybindDisplay()
        if not self._keybindScrollFrame then return end
        
        
        for _, child in pairs(self._keybindScrollFrame:GetChildren()) do
            if child:IsA("Frame") and child.Name == "KeybindEntry" then
                child:Destroy()
            end
        end
        

        
        local layoutOrder = 1
        
        
        for id, keybindData in pairs(self._keybinds) do
            local shouldShow = false
            
            if keybindData.type == "Keybind" then
                
                shouldShow = keybindData.showInList
            elseif keybindData.type == "ToggleKeybind" then
                
                
                if keybindData.keybindObject and keybindData.keybindObject.GetToggle then
                    local ok, toggled = pcall(function()
                        return keybindData.keybindObject:GetToggle()
                    end)
                    shouldShow = ok and (toggled == true) or false
                else
                    shouldShow = keybindData.toggleEnabled == true
                end
            end
            
            if keybindData.keybindObject and keybindData.keybindObject._excludeFromKeybindList then
                shouldShow = false
            end
            if shouldShow then
                
                if keybindData.keybindObject then
                    if keybindData.type == "Keybind" then
                        
                        keybindData.active = keybindData.keybindObject._isActive and true or false
                    elseif keybindData.type == "ToggleKeybind" then
                        
                        local info = nil
                        local ok, res = pcall(function()
                            return keybindData.keybindObject:Get()
                        end)
                        if ok then info = res end
                        if info then
                            keybindData.toggleEnabled = info.Toggle and true or false
                            keybindData.active = info.Active and true or false
                            if info.KeyName then keybindData.key = info.KeyName end
                        else
                            
                            local ok2, toggled = pcall(function()
                                return keybindData.keybindObject:GetToggle()
                            end)
                            keybindData.toggleEnabled = ok2 and (toggled == true) or false
                            keybindData.active = keybindData.toggleEnabled
                        end
                    end
                end
                
                self:_createKeybindEntry(keybindData, layoutOrder)
                layoutOrder = layoutOrder + 1
            end
        end
    end
    
    
    function Library:_setupKeybindListDragging(frame, strokeElement, positionField)
        local isDragging = false
        local startPos = Vector2.new(0, 0)
        local frameStartPos = Vector2.new(0, 0)
        local dragOffset = Vector2.new(0, 0)
        local parentAbsAtStart = Vector2.new(0, 0)
        positionField = positionField or "_keybindListPosition"
        
        
        local function getMouseGuiPos(input)
            local pos
            if input and input.UserInputType == Enum.UserInputType.Touch then
                
                pos = Vector2.new(input.Position.X, input.Position.Y)
            else
                pos = UserInputService:GetMouseLocation()
                local ok, inset = pcall(function()
                    return SRV("GuiService"):GetGuiInset()
                end)
                if ok and typeof(inset) == "Vector2" then
                    pos = Vector2.new(pos.X, pos.Y - inset.Y)
                end
            end
            return pos
        end
        
        
        local dragHandle = frame:FindFirstChild("TitleBar") or frame
        self:_connect(dragHandle.InputBegan, function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                isDragging = true

                startPos = getMouseGuiPos(input)
                frameStartPos = Vector2.new(frame.AbsolutePosition.X, frame.AbsolutePosition.Y)

                dragOffset = startPos - frameStartPos
                
                if frame.Parent and frame.Parent.AbsolutePosition then
                    parentAbsAtStart = Vector2.new(frame.Parent.AbsolutePosition.X, frame.Parent.AbsolutePosition.Y)
                else
                    parentAbsAtStart = Vector2.new(0, 0)
                end
                
                
                T(strokeElement, 0.15, {Color = Theme.Accent, Thickness = 2}):Play()
            end
        end)

        self:_connect(UserInputService.InputChanged, function(input)
            if not isDragging then return end
            
            local currentPos
            if input.UserInputType == Enum.UserInputType.MouseMovement then
                currentPos = getMouseGuiPos(input)
            elseif input.UserInputType == Enum.UserInputType.Touch then
                currentPos = getMouseGuiPos(input)
            else
                return
            end
            
            
            local parentAbsNow = Vector2.new(0, 0)
            if frame.Parent and frame.Parent.AbsolutePosition then
                parentAbsNow = Vector2.new(frame.Parent.AbsolutePosition.X, frame.Parent.AbsolutePosition.Y)
            end
            
            local relX = currentPos.X - parentAbsNow.X
            local relY = currentPos.Y - parentAbsNow.Y
            
            local newX = relX - dragOffset.X
            local newY = relY - dragOffset.Y

            
            local containerW, containerH = 0, 0
            if frame.Parent and frame.Parent.AbsoluteSize then
                containerW = frame.Parent.AbsoluteSize.X
                containerH = frame.Parent.AbsoluteSize.Y
            else
                local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
                containerW, containerH = vp.X, vp.Y
            end
            local frameSize = frame.AbsoluteSize
            newX = math.clamp(newX, 0, math.max(0, containerW - frameSize.X))
            newY = math.clamp(newY, 0, math.max(0, containerH - frameSize.Y))

            
            frame.Position = UDim2.fromOffset(newX, newY)
        end)

        self:_connect(UserInputService.InputEnded, function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                if isDragging then
                    isDragging = false
                    T(strokeElement, 0.2, {Color = Theme.Stroke, Thickness = 1}):Play()
                    pcall(function()
                        if Library then
                            Library[positionField] = {
                                X = frame.Position.X.Scale,
                                XOffset = frame.Position.X.Offset,
                                Y = frame.Position.Y.Scale,
                                YOffset = frame.Position.Y.Offset
                            }
                        end
                    end)
                end
            end
        end)
    end
    
    
    function Library:_createKeybindList()
        if self._keybindList then
            pcall(function() self._keybindList:Destroy() end)
        end
        
        
        local libraryGui = nil
        for _, gui in pairs(CoreGui:GetChildren()) do
            if gui:IsA("ScreenGui") and gui.DisplayOrder == 999999 then
                libraryGui = gui
                break
            end
        end
        
        if not libraryGui then
            return
        end
        
        
        self._keybindList = Create("ScreenGui", {
            Name = "KeybindList",
            ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
            Parent = libraryGui,
            IgnoreGuiInset = true,
            ResetOnSpawn = false,
            DisplayOrder = 999998
        })
        
        
        local mainFrame = Create("TextButton", {
            Name = "MainFrame",
            Size = UDim2.fromOffset(240, 300),
            Position = UDim2.new(0, 16, 0.5, -150), 
            BackgroundColor3 = Theme.Bg,
            AutoButtonColor = false,
            BorderSizePixel = 0,
            Text = "",
            Parent = self._keybindList
        })
        
        Create("UICorner", {CornerRadius = UDim.new(0, 8), Parent = mainFrame})
        
        
        local outerStroke = Create("UIStroke", {
            Color = Theme.Stroke,
            Thickness = 1,
            Transparency = 0.2,
            Parent = mainFrame
        })
        
        
        local accentFrame = Create("Frame", {
            Size = UDim2.new(1, -2, 1, -2),
            Position = UDim2.fromOffset(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Parent = mainFrame
        })
        
        Create("UICorner", {CornerRadius = UDim.new(0, 7), Parent = accentFrame})
        Create("UIStroke", {
            Color = Theme.Accent,
            Thickness = 1,
            Transparency = 0.7,
            Parent = accentFrame
        })
        
        
        local titleBar = Create("Frame", {
            Name = "TitleBar",
            Size = UDim2.new(1, 0, 0, 36),
            BackgroundColor3 = Theme.Panel,
            BorderSizePixel = 0,
            Parent = mainFrame
        })
        
        Create("UICorner", {CornerRadius = UDim.new(0, 8), Parent = titleBar})
        Create("UIStroke", {
            Color = Theme.Stroke,
            Thickness = 1,
            Transparency = 0.5,
            Parent = titleBar
        })
        
        
        local _kbTitle = Create("TextLabel", {
            Name = "TitleText",
            Size = UDim2.new(1, -16, 1, 0),
            Position = UDim2.fromOffset(16, 0),
            BackgroundTransparency = 1,
            Text = "Keybind List",
            TextColor3 = Theme.Text,
            TextSize = 14,
            Font = Fonts.Bold,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = titleBar
        })
        pcall(function() _kbTitle:SetAttribute("DendriteNoTranslate", true) end)
        
        
        self._keybindScrollFrame = Create("ScrollingFrame", {
            Name = "ScrollingFrame",
            Size = UDim2.new(1, -12, 1, -48),
            Position = UDim2.fromOffset(6, 42),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 6,
            ScrollBarImageColor3 = Theme.Scrollbar,
            ScrollBarImageTransparency = 0.4,
            CanvasSize = UDim2.fromOffset(0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Parent = mainFrame
        })
        
        
        Create("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 4),
            Parent = self._keybindScrollFrame
        })
        
            Create("UIPadding", {
                PaddingLeft = UDim.new(0, 8),
                PaddingRight = UDim.new(0, 8),
                PaddingTop = UDim.new(0, 4),
                PaddingBottom = UDim.new(0, 4),
                Parent = self._keybindScrollFrame
            })        
            pcall(function()
                local kp = Library and Library._keybindListPosition
                if kp and type(kp) == "table" then
                    mainFrame.Position = UDim2.new(kp.X or 0, kp.XOffset or 0, kp.Y or 0, kp.YOffset or 0)
                end
                local ks = Library and Library._keybindListSize
                if ks then
                    
                    if typeof and typeof(ks) == "UDim2" then
                        mainFrame.Size = ks
                    elseif type(ks) == 'table' then
                        if ks.__t == 'ud2' and type(ks.x) == 'table' and type(ks.y) == 'table' then
                            mainFrame.Size = UDim2.new(ks.x[1] or 0, ks.x[2] or 0, ks.y[1] or 0, ks.y[2] or 0)
                        elseif ks.X and ks.Y then
                            mainFrame.Size = UDim2.new(ks.X or 0, ks.XOffset or 0, ks.Y or 0, ks.YOffset or 0)
                        end
                    end
                end
            end)
            self:_setupKeybindListDragging(mainFrame, outerStroke)

            
            do
                local grip = Create("Frame", {Name = "ResizeGrip", BackgroundTransparency = 1, Size = UDim2.fromOffset(26,26), Position = UDim2.new(1, 0, 1, 0), AnchorPoint = Vector2.new(1,1), ZIndex = mainFrame.ZIndex + 5, Parent = mainFrame})
                local gripRoot = Create("Frame", {BackgroundTransparency = 1, Size = UDim2.fromOffset(16,16), AnchorPoint = Vector2.new(1,1), Position = UDim2.new(1,-4,1,-4), ZIndex = grip.ZIndex + 1, Parent = grip})
                local dotSize = 2
                local dotPositions = {
                    {x = 12, y = 12}, {x = 8, y = 12}, {x = 12, y = 8}, {x = 4, y = 12}, {x = 8, y = 8}, {x = 12, y = 4}
                }
                for i, pos in ipairs(dotPositions) do
                    Create("Frame", {
                        BackgroundColor3 = Theme.Accent,
                        BackgroundTransparency = 0.4,
                        BorderSizePixel = 0,
                        Size = UDim2.fromOffset(dotSize, dotSize),
                        Position = UDim2.fromOffset(pos.x, pos.y),
                        ZIndex = gripRoot.ZIndex + i,
                        Parent = gripRoot
                    }, {Create("UICorner", {CornerRadius = UDim.new(0,1)})})
                end

                local resizing = false
                local startMouse, startSize
                local minW, minH = 240, 300 

                self:_connect(grip.InputBegan, function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        resizing = true
                        local pos = (input.UserInputType == Enum.UserInputType.Touch) and input.Position or UserInputService:GetMouseLocation()
                        startMouse = Vector2.new(pos.X, pos.Y)
                        startSize = mainFrame.AbsoluteSize
                        self:_connect(input.Changed, function() if input.UserInputState == Enum.UserInputState.End then resizing = false end end)
                    end
                end)

                self:_connect(UserInputService.InputChanged, function(input)
                    if not resizing then return end
                    if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
                    local pos = (input.UserInputType == Enum.UserInputType.Touch) and input.Position or UserInputService:GetMouseLocation()
                    local dx = pos.X - startMouse.X
                    local dy = pos.Y - startMouse.Y
                    local newW = math.max(minW, math.floor(startSize.X + dx))
                    local newH = math.max(minH, math.floor(startSize.Y + dy))
                    mainFrame.Size = UDim2.fromOffset(newW, newH)
                end)

                self:_connect(grip.InputEnded, function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        if resizing then
                            resizing = false
                            pcall(function()
                                if Library and mainFrame then
                                    Library._keybindListSize = mainFrame.Size
                                    Library._keybindListPosition = mainFrame.Position
                                end
                            end)
                        end
                    end
                end)
            end
        
    
        self:_updateKeybindDisplay()
    
    self:_applyKeybindListTransparency(self._keybindListTransparency or 0, 0)

        pcall(function()
            if self._bgImageEnabled == true and self._applyBackgroundImage then
                self:_applyBackgroundImage()
            end
        end)
        
        
        task.spawn(function()
            while self._keybindList and self._keybindList.Parent do
                task.wait(0.3)
                if self._keybindListVisible then
                    self:_updateKeybindDisplay()
                    
                    self:_applyKeybindListTransparency(self._keybindListTransparency, 0)
                end
            end
        end)
    end
    
    
    function Library:_addKeybind(name, key, type, data)
        local id = name .. "_" .. (key or "None") .. "_" .. type
        self._keybinds[id] = {
            name = name,
            key = key,
            type = type,
            active = data.active or false,
            toggleEnabled = data.toggleEnabled or false,
            showInList = data.showInList ~= false,
            keybindObject = data.keybindObject
        }
        return id
    end
    
    function Library:_updateKeybind(id, updates)
        if self._keybinds[id] then
            for k, v in pairs(updates) do
                self._keybinds[id][k] = v
            end
        end
    end
    
    function Library:_toggleKeybindInList(id)
        if self._keybinds[id] then
            local control = self._keybinds[id].keybindObject
            if control and control._excludeFromKeybindList then
                self._keybinds[id].showInList = false
                return false
            end
            self._keybinds[id].showInList = not self._keybinds[id].showInList
            return self._keybinds[id].showInList
        end
        return false
    end
    
    function Library:_removeKeybind(id)
        if self._keybinds[id] then
            self._keybinds[id] = nil
        end
    end
    
    
    function Library:ShowKeybindList(visible)
        self._keybindListVisible = (visible == true)
        
        if self._keybindListVisible then
            if not self._keybindList or not self._keybindList.Parent then
                self:_createKeybindList()
                pcall(function()
                    if self._bgImageEnabled == true and self._applyBackgroundImage then
                        self:_applyBackgroundImage()
                    end
                end)
            else
                self._keybindList.Enabled = true
                pcall(function()
                    if self._bgImageEnabled == true and self._applyBackgroundImage then
                        self:_applyBackgroundImage()
                    end
                end)
            end
        else
            if self._keybindList and self._keybindList.Parent then
                self._keybindList.Enabled = false
            end
        end
    end
    
    function Library:GetKeybindListVisibility()
        return self._keybindListVisible
    end
    
    function Library:ToggleKeybindList()
        self:ShowKeybindList(not self._keybindListVisible)
    end
end

do
    Library._radar = nil
    Library._radarFrame = nil
    Library._radarViewport = nil
    Library._radarVisible = false
    Library._radarDots = Library._radarDots or {}
    Library._radarPosition = Library._radarPosition or {
        X = 0,
        XOffset = 16,
        Y = 0,
        YOffset = 56
    }
    Library._radarSize = Library._radarSize or UDim2.fromOffset(210, 228)
    Library._radarRange = Library._radarRange or 180
    Library._radarMode = (Library._radarMode == "round") and "round" or "square"
    Library._radarTeamCheck = Library._radarTeamCheck ~= false

    function Library:_hideRadarDots()
        for _, dot in pairs(self._radarDots or {}) do
            if dot then
                dot.Visible = false
            end
        end
    end

    function Library:_cleanupRadarDots(activePlayers)
        local dots = self._radarDots or {}
        for player, dot in pairs(dots) do
            if not activePlayers[player] then
                if dot and dot.Parent then
                    pcall(function() dot:Destroy() end)
                end
                dots[player] = nil
            end
        end
    end

    function Library:_ensureRadarDot(container, player)
        self._radarDots = self._radarDots or {}
        local dot = self._radarDots[player]
        if dot and dot.Parent then
            return dot
        end

        dot = Create("Frame", {
            Name = "Dot_" .. tostring(player and (player.UserId or player.Name) or "Unknown"),
            Size = UDim2.fromOffset(6, 6),
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = Theme.Accent,
            BorderSizePixel = 0,
            Visible = false,
            ZIndex = (container.ZIndex or 1) + 4,
            Parent = container
        })
        Create("UICorner", {CornerRadius = UDim.new(1, 0), Parent = dot})
        Create("UIStroke", {
            Name = "Outline",
            Color = Theme.Stroke,
            Thickness = 1,
            Transparency = 0.15,
            Parent = dot
        })
        Create("Frame", {
            Name = "Core",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(2, 2),
            BackgroundColor3 = Theme.Accent,
            BorderSizePixel = 0,
            Parent = dot
        }, {
            Create("UICorner", {CornerRadius = UDim.new(1, 0)})
        })
        self._radarDots[player] = dot
        return dot
    end

    function Library:_isRadarSameTeam(player)
        local players = SRV("Players")
        local localPlayer = players and players.LocalPlayer
        local sameTeam = false
        pcall(function()
            sameTeam = localPlayer and localPlayer.Team ~= nil and player and player.Team == localPlayer.Team
        end)
        return sameTeam == true
    end

    function Library:_getRadarLibraryGui()
        for _, gui in pairs(CoreGui:GetChildren()) do
            if gui:IsA("ScreenGui") and gui.DisplayOrder == 999999 then
                return gui
            end
        end
        return nil
    end

    function Library:_getRadarLocalRoot()
        local players = SRV("Players")
        local localPlayer = players and players.LocalPlayer
        if not localPlayer then
            return nil, nil
        end
        local character = localPlayer.Character
        if not character then
            return localPlayer, nil
        end
        local root = character.PrimaryPart or character:FindFirstChild("HumanoidRootPart")
        return localPlayer, root
    end

    function Library:_getRadarRelativePosition(worldPosition, originRoot)
        if not originRoot then
            return nil
        end

        local look = nil
        local camera = workspace.CurrentCamera
        if camera then
            local cameraLook = camera.CFrame.LookVector
            local flatCameraLook = Vector3.new(cameraLook.X, 0, cameraLook.Z)
            if flatCameraLook.Magnitude > 0.001 then
                look = flatCameraLook.Unit
            end
        end

        if not look then
            local rootLook = originRoot.CFrame.LookVector
            local flatRootLook = Vector3.new(rootLook.X, 0, rootLook.Z)
            if flatRootLook.Magnitude > 0.001 then
                look = flatRootLook.Unit
            else
                look = Vector3.new(0, 0, -1)
            end
        end

        local basis = CFrame.lookAt(originRoot.Position, originRoot.Position + look)
        local relative = basis:PointToObjectSpace(worldPosition)
        return Vector2.new(relative.X, relative.Z)
    end

    function Library:_getRadarDotColor(player, humanoid)
        if self:_isRadarSameTeam(player) then
            return Theme.RadarAlly or Theme.Good
        end
        return Theme.RadarEnemy or Theme.Bad
    end

    function Library:GetRadarTeamCheck()
        return self._radarTeamCheck ~= false
    end

    function Library:SetRadarTeamCheck(enabled)
        self._radarTeamCheck = (enabled ~= false)
        if self._radar and self._radar.Parent and self._radar.Enabled then
            self:_updateRadarDisplay()
        end
    end

    function Library:GetRadarMode()
        return (self._radarMode == "round") and "round" or "square"
    end

    function Library:SetRadarMode(mode, silent)
        local normalized = (type(mode) == "string" and mode:lower() == "round") and "round" or "square"
        self._radarMode = normalized

        if self._radarViewportCorner then
            self._radarViewportCorner.CornerRadius = (normalized == "round") and UDim.new(1, 0) or UDim.new(0, 0)
        end

        if self._radarGridCells then
            for i = 1, #self._radarGridCells do
                local cell = self._radarGridCells[i]
                if cell then cell.Visible = (normalized ~= "round") end
            end
        end
        if self._radarGridLines then
            for i = 1, #self._radarGridLines do
                local line = self._radarGridLines[i]
                if line then line.Visible = (normalized ~= "round") end
            end
        end
        if self._radarRoundRings then
            for i = 1, #self._radarRoundRings do
                local ring = self._radarRoundRings[i]
                if ring then ring.Visible = (normalized == "round") end
            end
        end

        if self._radar and self._radar.Parent and self._radar.Enabled then
            self:_updateRadarDisplay()
        end

        if not silent then
            local ui = Window and Window._lastThemeUI
            if ui and ui.RadarMode and ui.RadarMode.Set then
                ui.RadarMode:Set((normalized == "round") and "Round" or "Square", true)
            end
        end
    end

    function Library:_updateRadarLayout()
        local frame = self._radarFrame
        local body = self._radarBody
        local viewport = self._radarViewport
        local footer = self._radarFooterLabel
        if not (frame and body and viewport and footer) then
            return
        end

        viewport.Size = UDim2.new(1, 0, 1, -18)
        viewport.Position = UDim2.fromOffset(0, 0)
        footer.Position = UDim2.new(0, 0, 1, -14)
        footer.Size = UDim2.new(1, 0, 0, 14)

    end

    function Library:_updateRadarDisplay()
        local gui = self._radar
        local frame = self._radarFrame
        local viewport = self._radarViewport
        if not (gui and gui.Parent and frame and viewport) then
            return
        end

        self:_updateRadarLayout()

        if self._radarOuterStroke then self._radarOuterStroke.Color = Theme.Stroke end
        if self._radarAccentStroke then self._radarAccentStroke.Color = Theme.Accent end
        if self._radarTitleStroke then self._radarTitleStroke.Color = Theme.Stroke end
        if self._radarViewportStroke then self._radarViewportStroke.Color = Theme.Stroke end
        if self._radarTitleBar then self._radarTitleBar.BackgroundColor3 = Theme.Panel end
        if self._radarBody then self._radarBody.BackgroundColor3 = Theme.Bg end
        if self._radarViewport then self._radarViewport.BackgroundColor3 = Theme.Panel end
        if self._radarCenterDot then self._radarCenterDot.BackgroundColor3 = Theme.RadarLocalOutline or Theme.Accent end
        if self._radarCenterCore then self._radarCenterCore.BackgroundColor3 = Theme.RadarLocal or Theme.Text end
        if self._radarCenterDotStroke then self._radarCenterDotStroke.Color = Theme.Panel end
        if self._radarCrossX then self._radarCrossX.BackgroundColor3 = Theme.RadarGrid or Theme.Stroke end
        if self._radarCrossY then self._radarCrossY.BackgroundColor3 = Theme.RadarGrid or Theme.Stroke end
        if self._radarGridLines then
            for i = 1, #self._radarGridLines do
                local line = self._radarGridLines[i]
                if line then line.BackgroundColor3 = Theme.RadarGrid or Theme.Stroke end
            end
        end
        if self._radarGridCells then
            for i = 1, #self._radarGridCells do
                local cell = self._radarGridCells[i]
                if cell then cell.BackgroundColor3 = Theme.RadarGrid or Theme.Stroke end
            end
        end
        if self._radarRoundRings then
            for i = 1, #self._radarRoundRings do
                local ring = self._radarRoundRings[i]
                if ring then
                    local stroke = ring:FindFirstChild("Stroke")
                    if stroke then stroke.Color = Theme.RadarGrid or Theme.Stroke end
                end
            end
        end
        if self._radarTitleLabel then self._radarTitleLabel.TextColor3 = Theme.Text end
        if self._radarFooterLabel then self._radarFooterLabel.TextColor3 = Theme.SubText end

        local localPlayer, localRoot = self:_getRadarLocalRoot()
        if not (localPlayer and localRoot) then
            self:_hideRadarDots()
            if self._radarTitleLabel then self._radarTitleLabel.Text = "Radar" end
            if self._radarFooterLabel then self._radarFooterLabel.Text = "Waiting for character" end
            return
        end

        local viewportSize = viewport.AbsoluteSize
        if viewportSize.X <= 0 or viewportSize.Y <= 0 then
            return
        end

        local center = Vector2.new(viewportSize.X * 0.5, viewportSize.Y * 0.5)
        local halfWidth = math.max(12, viewportSize.X * 0.5 - 8)
        local halfHeight = math.max(12, viewportSize.Y * 0.5 - 8)
        local range = math.max(60, tonumber(self._radarRange) or 180)
        local mode = self:GetRadarMode()
        local scaleX = halfWidth / range
        local scaleY = halfHeight / range
        if mode == "round" then
            local radius = math.max(12, math.min(halfWidth, halfHeight))
            scaleX = radius / range
            scaleY = radius / range
        end
        local activePlayers = {}
        local visibleCount = 0
        local players = SRV("Players")

        for _, player in ipairs(players:GetPlayers()) do
            if player ~= localPlayer then
                activePlayers[player] = true

                local dot = self:_ensureRadarDot(viewport, player)
                local character = player.Character
                local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                local root = character and (character.PrimaryPart or character:FindFirstChild("HumanoidRootPart"))

                if humanoid and humanoid.Health > 0 and root then
                    local relative = self:_getRadarRelativePosition(root.Position, localRoot)
                    if relative then
                        local isSameTeam = self:_isRadarSameTeam(player)
                        local blockedByTeamCheck = (self:GetRadarTeamCheck() and isSameTeam)
                        if blockedByTeamCheck then
                            dot.Visible = false
                        else
                            local offset = Vector2.new(relative.X * scaleX, relative.Y * scaleY)
                            local dotSize = isSameTeam and 6 or 8
                            if mode == "round" then
                                local radius = math.max(12, math.min(halfWidth, halfHeight))
                                if offset.Magnitude > radius and offset.Magnitude > 0 then
                                    offset = offset.Unit * radius
                                    dotSize = isSameTeam and 4 or 6
                                end
                            else
                                local clampedX = math.clamp(offset.X, -halfWidth, halfWidth)
                                local clampedY = math.clamp(offset.Y, -halfHeight, halfHeight)
                                if clampedX ~= offset.X or clampedY ~= offset.Y then
                                    offset = Vector2.new(clampedX, clampedY)
                                    dotSize = isSameTeam and 4 or 6
                                else
                                    offset = Vector2.new(clampedX, clampedY)
                                end
                            end

                            dot.Size = UDim2.fromOffset(dotSize, dotSize)
                            dot.Rotation = isSameTeam and 0 or 45
                            dot.Position = UDim2.fromOffset(math.floor(center.X + offset.X + 0.5), math.floor(center.Y + offset.Y + 0.5))
                            dot.BackgroundColor3 = self:_getRadarDotColor(player, humanoid)
                            local outline = dot:FindFirstChild("Outline")
                            local core = dot:FindFirstChild("Core")
                            local coreSize = math.max(2, dotSize - (isSameTeam and 3 or 4))
                            if core then
                                core.Size = UDim2.fromOffset(coreSize, coreSize)
                                core.Rotation = dot.Rotation
                                core.BackgroundColor3 = isSameTeam and (Theme.RadarAlly or Theme.Good) or (Theme.RadarEnemy or Theme.Bad)
                            end
                            if outline then
                                outline.Color = isSameTeam and (Theme.Stroke or Theme.Panel) or (Theme.RadarEnemyOutline or Theme.Text)
                                outline.Transparency = isSameTeam and 0.28 or 0.05
                            end
                            dot.Visible = true
                            visibleCount = visibleCount + 1
                        end
                    else
                        dot.Visible = false
                    end
                else
                    dot.Visible = false
                end
            end
        end

        self:_cleanupRadarDots(activePlayers)

        if self._radarTitleLabel then self._radarTitleLabel.Text = "Radar" end
        if self._radarFooterLabel then self._radarFooterLabel.Text = tostring(range) .. " studs  |  " .. tostring(visibleCount) .. " visible" end
    end

    function Library:_createRadar()
        if self._radar then
            pcall(function() self._radar:Destroy() end)
        end

        local libraryGui = self:_getRadarLibraryGui()
        if not libraryGui then
            return
        end

        self._radarDots = {}
        self._radar = Create("ScreenGui", {
            Name = "Radar",
            Parent = libraryGui,
            IgnoreGuiInset = true,
            ResetOnSpawn = false,
            DisplayOrder = 999998,
            ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        })

        local mainFrame = Create("TextButton", {
            Name = "MainFrame",
            Size = UDim2.fromOffset(210, 228),
            Position = UDim2.new(0, 16, 0, 56),
            BackgroundColor3 = Theme.Bg,
            AutoButtonColor = false,
            BorderSizePixel = 0,
            Text = "",
            Parent = self._radar
        })
        Create("UICorner", {CornerRadius = UDim.new(0, 8), Parent = mainFrame})

        local outerStroke = Create("UIStroke", {
            Color = Theme.Stroke,
            Thickness = 1,
            Transparency = 0.2,
            Parent = mainFrame
        })

        local accentFrame = Create("Frame", {
            Size = UDim2.new(1, -2, 1, -2),
            Position = UDim2.fromOffset(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Parent = mainFrame
        })
        Create("UICorner", {CornerRadius = UDim.new(0, 7), Parent = accentFrame})
        local accentStroke = Create("UIStroke", {
            Color = Theme.Accent,
            Thickness = 1,
            Transparency = 0.7,
            Parent = accentFrame
        })

        local titleBar = Create("Frame", {
            Name = "TitleBar",
            Size = UDim2.new(1, 0, 0, 32),
            BackgroundColor3 = Theme.Panel,
            BorderSizePixel = 0,
            Parent = mainFrame
        })
        Create("UICorner", {CornerRadius = UDim.new(0, 8), Parent = titleBar})
        local titleStroke = Create("UIStroke", {
            Color = Theme.Stroke,
            Thickness = 1,
            Transparency = 0.5,
            Parent = titleBar
        })

        local titleLabel = Create("TextLabel", {
            Name = "TitleText",
            Size = UDim2.new(1, -14, 1, 0),
            Position = UDim2.fromOffset(14, 0),
            BackgroundTransparency = 1,
            Text = "Radar",
            TextColor3 = Theme.Text,
            TextSize = 13,
            Font = Fonts.Bold,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = titleBar
        })
        pcall(function() titleLabel:SetAttribute("DendriteNoTranslate", true) end)

        local body = Create("Frame", {
            Name = "Body",
            Size = UDim2.new(1, -12, 1, -42),
            Position = UDim2.fromOffset(6, 36),
            BackgroundColor3 = Theme.Bg,
            BackgroundTransparency = 0.12,
            BorderSizePixel = 0,
            Parent = mainFrame
        })

        local viewport = Create("Frame", {
            Name = "Viewport",
            Size = UDim2.fromOffset(154, 154),
            Position = UDim2.new(0.5, -77, 0, 4),
            BackgroundColor3 = Theme.Panel,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = body
        })
        local viewportCorner = Create("UICorner", {
            CornerRadius = (self:GetRadarMode() == "round") and UDim.new(1, 0) or UDim.new(0, 0),
            Parent = viewport
        })
        local viewportStroke = Create("UIStroke", {
            Color = Theme.Stroke,
            Thickness = 1,
            Transparency = 0.15,
            Parent = viewport
        })

        local gridLayer = Create("Frame", {
            Name = "GridLayer",
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = (viewport.ZIndex or 1) + 1,
            Parent = viewport
        })
        local gridCells = {}
        for row = 0, 3 do
            for col = 0, 3 do
                if ((row + col) % 2) == 0 then
                    local cell = Create("Frame", {
                        BackgroundColor3 = Theme.RadarGrid,
                        BackgroundTransparency = 0.94,
                        BorderSizePixel = 0,
                        Size = UDim2.fromScale(0.25, 0.25),
                        Position = UDim2.fromScale(col * 0.25, row * 0.25),
                        ZIndex = gridLayer.ZIndex,
                        Parent = gridLayer
                    })
                    gridCells[#gridCells + 1] = cell
                end
            end
        end
        local gridLines = {}
        for step = 1, 3 do
            local vertical = Create("Frame", {
                BackgroundColor3 = Theme.RadarGrid,
                BackgroundTransparency = 0.82,
                BorderSizePixel = 0,
                Size = UDim2.new(0, 1, 1, 0),
                Position = UDim2.new(step * 0.25, 0, 0, 0),
                ZIndex = gridLayer.ZIndex + 1,
                Parent = gridLayer
            })
            local horizontal = Create("Frame", {
                BackgroundColor3 = Theme.RadarGrid,
                BackgroundTransparency = 0.82,
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 0, 1),
                Position = UDim2.new(0, 0, step * 0.25, 0),
                ZIndex = gridLayer.ZIndex + 1,
                Parent = gridLayer
            })
            gridLines[#gridLines + 1] = vertical
            gridLines[#gridLines + 1] = horizontal
        end

        local roundRings = {}
        for _, scale in ipairs({ 0.34, 0.66, 0.98 }) do
            local ring = Create("Frame", {
                Name = "RoundRing",
                Size = UDim2.fromScale(scale, scale),
                Position = UDim2.fromScale(0.5, 0.5),
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Visible = false,
                ZIndex = gridLayer.ZIndex + 1,
                Parent = viewport
            })
            Create("UICorner", {CornerRadius = UDim.new(1, 0), Parent = ring})
            Create("UIStroke", {
                Name = "Stroke",
                Color = Theme.RadarGrid,
                Thickness = 1,
                Transparency = 0.72,
                Parent = ring
            })
            roundRings[#roundRings + 1] = ring
        end

        local crossX = Create("Frame", {
            Name = "CrossX",
            Size = UDim2.new(1, -18, 0, 1),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = Theme.RadarGrid,
            BackgroundTransparency = 0.45,
            BorderSizePixel = 0,
            ZIndex = gridLayer.ZIndex + 2,
            Parent = viewport
        })

        local crossY = Create("Frame", {
            Name = "CrossY",
            Size = UDim2.new(0, 1, 1, -18),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = Theme.RadarGrid,
            BackgroundTransparency = 0.45,
            BorderSizePixel = 0,
            ZIndex = gridLayer.ZIndex + 2,
            Parent = viewport
        })

        local centerDot = Create("Frame", {
            Name = "CenterDot",
            Size = UDim2.fromOffset(12, 12),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = Theme.RadarLocalOutline,
            BorderSizePixel = 0,
            Rotation = 45,
            ZIndex = gridLayer.ZIndex + 4,
            Parent = viewport
        })
        local centerDotStroke = Create("UIStroke", {
            Color = Theme.Panel,
            Thickness = 1,
            Transparency = 0.05,
            Parent = centerDot
        })
        local centerCore = Create("Frame", {
            Name = "CenterCore",
            Size = UDim2.fromOffset(6, 6),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = Theme.RadarLocal,
            BorderSizePixel = 0,
            Rotation = 45,
            ZIndex = centerDot.ZIndex + 1,
            Parent = centerDot
        })

        local footerLabel = Create("TextLabel", {
            Name = "FooterLabel",
            Size = UDim2.new(1, 0, 0, 14),
            Position = UDim2.new(0, 0, 1, -14),
            BackgroundTransparency = 1,
            Text = "180 studs  |  0 visible",
            TextColor3 = Theme.SubText,
            TextSize = 11,
            Font = Fonts.Medium,
            TextXAlignment = Enum.TextXAlignment.Center,
            Parent = body
        })
        pcall(function() footerLabel:SetAttribute("DendriteNoTranslate", true) end)

        pcall(function()
            local rp = Library and Library._radarPosition
            if rp and type(rp) == "table" then
                mainFrame.Position = UDim2.new(rp.X or 0, rp.XOffset or 0, rp.Y or 0, rp.YOffset or 0)
            end
            local rs = Library and Library._radarSize
            if rs then
                if typeof and typeof(rs) == "UDim2" then
                    mainFrame.Size = rs
                elseif type(rs) == "table" then
                    if rs.__t == "ud2" and type(rs.x) == "table" and type(rs.y) == "table" then
                        mainFrame.Size = UDim2.new(rs.x[1] or 0, rs.x[2] or 0, rs.y[1] or 0, rs.y[2] or 0)
                    elseif rs.X and rs.Y then
                        mainFrame.Size = UDim2.new(rs.X or 0, rs.XOffset or 0, rs.Y or 0, rs.YOffset or 0)
                    end
                end
            end
        end)

        self:_setupKeybindListDragging(mainFrame, outerStroke, "_radarPosition")

        do
            local grip = Create("Frame", {Name = "ResizeGrip", BackgroundTransparency = 1, Size = UDim2.fromOffset(26, 26), Position = UDim2.new(1, 0, 1, 0), AnchorPoint = Vector2.new(1, 1), ZIndex = mainFrame.ZIndex + 5, Parent = mainFrame})
            local gripRoot = Create("Frame", {BackgroundTransparency = 1, Size = UDim2.fromOffset(16, 16), AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -4, 1, -4), ZIndex = grip.ZIndex + 1, Parent = grip})
            local dotSize = 2
            local dotPositions = {
                {x = 12, y = 12}, {x = 8, y = 12}, {x = 12, y = 8}, {x = 4, y = 12}, {x = 8, y = 8}, {x = 12, y = 4}
            }
            for i, pos in ipairs(dotPositions) do
                Create("Frame", {
                    BackgroundColor3 = Theme.Accent,
                    BackgroundTransparency = 0.4,
                    BorderSizePixel = 0,
                    Size = UDim2.fromOffset(dotSize, dotSize),
                    Position = UDim2.fromOffset(pos.x, pos.y),
                    ZIndex = gripRoot.ZIndex + i,
                    Parent = gripRoot
                }, {Create("UICorner", {CornerRadius = UDim.new(0, 1)})})
            end

            local resizing = false
            local startMouse, startSize
            local minW, minH = 190, 208

            self:_connect(grip.InputBegan, function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    resizing = true
                    local pos = (input.UserInputType == Enum.UserInputType.Touch) and input.Position or UserInputService:GetMouseLocation()
                    startMouse = Vector2.new(pos.X, pos.Y)
                    startSize = mainFrame.AbsoluteSize
                    self:_connect(input.Changed, function()
                        if input.UserInputState == Enum.UserInputState.End then
                            resizing = false
                        end
                    end)
                end
            end)

            self:_connect(UserInputService.InputChanged, function(input)
                if not resizing then return end
                if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
                local pos = (input.UserInputType == Enum.UserInputType.Touch) and input.Position or UserInputService:GetMouseLocation()
                local dx = pos.X - startMouse.X
                local dy = pos.Y - startMouse.Y
                local newW = math.max(minW, math.floor(startSize.X + dx))
                local newH = math.max(minH, math.floor(startSize.Y + dy))
                mainFrame.Size = UDim2.fromOffset(newW, newH)
                Library._radarSize = mainFrame.Size
                self:_updateRadarLayout()
            end)

            self:_connect(grip.InputEnded, function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    if resizing then
                        resizing = false
                    end
                    pcall(function()
                        if Library and mainFrame then
                            Library._radarSize = mainFrame.Size
                            Library._radarPosition = {
                                X = mainFrame.Position.X.Scale,
                                XOffset = mainFrame.Position.X.Offset,
                                Y = mainFrame.Position.Y.Scale,
                                YOffset = mainFrame.Position.Y.Offset
                            }
                        end
                    end)
                end
            end)
        end

        self._radarFrame = mainFrame
        self._radarBody = body
        self._radarViewport = viewport
        self._radarOuterStroke = outerStroke
        self._radarAccentStroke = accentStroke
        self._radarTitleBar = titleBar
        self._radarTitleStroke = titleStroke
        self._radarTitleLabel = titleLabel
        self._radarViewportCorner = viewportCorner
        self._radarViewportStroke = viewportStroke
        self._radarGridCells = gridCells
        self._radarGridLines = gridLines
        self._radarRoundRings = roundRings
        self._radarCrossX = crossX
        self._radarCrossY = crossY
        self._radarCenterDot = centerDot
        self._radarCenterDotStroke = centerDotStroke
        self._radarCenterCore = centerCore
        self._radarFooterLabel = footerLabel

        self:SetRadarMode(self:GetRadarMode(), true)

        self:_updateRadarDisplay()
        self._radar.Enabled = self._radarVisible

        task.spawn(function()
            while self._radar and self._radar.Parent do
                task.wait(0.03)
                if self._radarVisible and self._radar.Enabled then
                    self:_updateRadarDisplay()
                else
                    self:_hideRadarDots()
                end
            end
        end)
    end

    function Library:SetRadarVisibility(visible, opts)
        if type(opts) == "table" then
            if opts.TeamCheck ~= nil then
                self:SetRadarTeamCheck(opts.TeamCheck)
            end
        elseif opts ~= nil then
            self:SetRadarTeamCheck(opts)
        end

        self._radarVisible = (visible == true)

        if self._radarVisible then
            if not self._radar or not self._radar.Parent then
                self:_createRadar()
            elseif self._radar then
                self._radar.Enabled = true
            end
        else
            if self._radar and self._radar.Parent then
                self._radar.Enabled = false
            end
            self:_hideRadarDots()
        end
    end

    function Library:GetRadarVisibility()
        return self._radarVisible
    end

    function Library:ToggleRadar()
        self:SetRadarVisibility(not self._radarVisible)
    end
end


function Library:_registerControl(c)
    self._controls[c.id] = c
    
    if type(c.id) == "string" and not string.find(c.id, "/", 1, true) then
        self.Flags[c.id] = c
    end

    local pending = rawget(self, "_pendingConfig")
    if type(pending) == "table" and type(rawget(self, "_applyConfigValue")) == "function" then
        local id = c.id
        local v = pending[id]
        local short = nil
        if v == nil and type(id) == "string" then
            short = id:match("([^/]+)$")
            if short then v = pending[short] end
        end

        if v ~= nil then
            local ok, applied = pcall(self._applyConfigValue, id, c, v)
            if ok and applied then
                pending[id] = nil
                if short and pending[short] == v then pending[short] = nil end
            end
        end
    end
    self._configRegistrationVersion = (self._configRegistrationVersion or 0) + 1
    self:_queueAutoLoad()
end
function Library:_queueAutoLoad()
    if type(self._runAutoLoad) ~= "function" or self._autoLoadAttempted or self._configLoadRequested or self._unloaded then return end
    if self._autoLoadQueued == self._configSession then return end
    local version, session = self._configRegistrationVersion, self._configSession
    self._autoLoadQueued = session
    self._autoLoadState = "Queued"
    task.defer(function()
        if self._configSession ~= session then return end
        self._autoLoadQueued = nil
        if self._unloaded then return end
        if self._autoLoadAttempted or self._configLoadRequested then return end
        if self._configRegistrationVersion ~= version then self:_queueAutoLoad(); return end
        self._runAutoLoad()
    end)
end
function Library:_dispatchConfigCallback(control)
    if type(control._configNotify) ~= "function" then return end
    local generation = self._configLoadGeneration
    task.defer(function()
        if self._unloaded or self._configLoadGeneration ~= generation then return end
        local ok, err = pcall(control._configNotify, control)
        if not ok then warn("Dendrite: config callback failed for " .. tostring(control.id) .. ": " .. tostring(err)) end
    end)
end
function Library:_setValue(id, v, s)
    local c = self._controls[id]
    if not (c and c.Set) then return false end
    if c._slots then return pcall(function() c:Set(v, nil, s) end) end
    return pcall(function() c:Set(v, s) end)
end
function Library:_getSnapshot() local d = {} for id, c in pairs(self._controls) do if c.Get then d[id] = c:Get() end end return d end


function Library:_createActiveUsersFooter(window,body,sidebar,z)
    local width=window._sidebarWidth or 100
    sidebar.Size=UDim2.new(0,width,1,-54)
    local outline=Create("Frame",{Name="SidebarOutline",BackgroundTransparency=1,BorderSizePixel=0,Size=UDim2.new(0,width,1,0),ZIndex=z+1,Parent=body},{Create("UICorner",{CornerRadius=UDim.new(0,4)})})
    local border=sidebar:FindFirstChildOfClass("UIStroke");if border then border.Parent=outline end
    local footer=Create("Frame",{Name="ActiveUsersFooter",BackgroundTransparency=1,BorderSizePixel=0,Position=UDim2.new(0,0,1,-54),Size=UDim2.fromOffset(width,54),ZIndex=z+2,Parent=body})
    local divider=Create("Frame",{BackgroundColor3=Theme.Stroke,BackgroundTransparency=0.65,BorderSizePixel=0,Position=UDim2.fromOffset(12,2),Size=UDim2.new(1,-24,0,1),ZIndex=z+2,Parent=footer})
    local row=Create("Frame",{Name="ActiveUsersValue",BackgroundTransparency=1,BorderSizePixel=0,Position=UDim2.fromOffset(6,9),Size=UDim2.new(1,-12,0,24),ZIndex=z+2,Parent=footer},{Create("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,HorizontalAlignment=Enum.HorizontalAlignment.Center,VerticalAlignment=Enum.VerticalAlignment.Center,SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(0,6)})})
    local neuron=Create("Frame",{Name="ActiveUsersNeuron",BackgroundTransparency=1,BorderSizePixel=0,Size=UDim2.fromOffset(22,22),LayoutOrder=1,ZIndex=z+3,Parent=row})
    local branches={};local motion={};local sparks={};local green=Theme.Accent;local bright=Theme.Accent:Lerp(Theme.Text,0.28)
    local function segment(ax,ay,bx,by,alpha)
        local dx,dy=bx-ax,by-ay
        local branch=Create("Frame",{BackgroundColor3=green,BackgroundTransparency=alpha,BorderSizePixel=0,AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromOffset((ax+bx)/2,(ay+by)/2),Size=UDim2.fromOffset(math.sqrt(dx*dx+dy*dy),1),Rotation=math.atan2(dy,dx)*180/math.pi,ZIndex=z+3,Parent=neuron},{Create("UICorner",{CornerRadius=UDim.new(1,0)})})
        branches[#branches+1]=branch
    end
    local endpoints={}
    for index,degrees in ipairs({-112,-65,-18,34,86,139,184}) do
        local angle=math.rad(degrees);local length=({10,10,9,10,9,10,8})[index];local jx,jy=11+math.cos(angle)*5.8,11+math.sin(angle)*5.8
        local ex,ey=11+math.cos(angle)*length,11+math.sin(angle)*length;endpoints[index]={ex,ey}
        segment(11,11,jx,jy,0.17);segment(jx,jy,ex,ey,0.34)
        for _,side in ipairs({-0.64,0.64}) do segment(jx,jy,jx+math.cos(angle+side)*3.9,jy+math.sin(angle+side)*3.9,0.48) end
    end
    local halo=Create("Frame",{Name="NeuronGlow",BackgroundColor3=green,BackgroundTransparency=0.85,BorderSizePixel=0,AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromOffset(11,11),Size=UDim2.fromOffset(11,11),ZIndex=z+4,Parent=neuron},{Create("UICorner",{CornerRadius=UDim.new(1,0)})})
    local haloScale=Create("UIScale",{Scale=0.9,Parent=halo})
    local core=Create("Frame",{Name="ActiveUsersNeuronCore",BackgroundColor3=green,BorderSizePixel=0,AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromOffset(11,11),Size=UDim2.fromOffset(5,5),ZIndex=z+5,Parent=neuron},{Create("UICorner",{CornerRadius=UDim.new(1,0)})})
    local nucleus=Create("Frame",{BackgroundColor3=bright,BackgroundTransparency=0.1,BorderSizePixel=0,AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromOffset(11,11),Size=UDim2.fromOffset(2,2),ZIndex=z+6,Parent=neuron},{Create("UICorner",{CornerRadius=UDim.new(1,0)})})
    motion[#motion+1]=TweenService:Create(haloScale,TweenInfo.new(1.7,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Scale=1.15})
    for index,ray in ipairs({2,5}) do
        local spark=Create("Frame",{Name="NeuronImpulse",Visible=false,BackgroundColor3=bright,BackgroundTransparency=0.2,BorderSizePixel=0,AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromOffset(11,11),Size=UDim2.fromOffset(2,2),ZIndex=z+4,Parent=neuron},{Create("UICorner",{CornerRadius=UDim.new(1,0)})})
        sparks[#sparks+1]=spark;motion[#motion+1]=TweenService:Create(spark,TweenInfo.new(1.8+index*0.2,Enum.EasingStyle.Sine,Enum.EasingDirection.Out,-1,false,index*0.35),{Position=UDim2.fromOffset(endpoints[ray][1],endpoints[ray][2]),BackgroundTransparency=1})
    end
    local countSlot=Create("Frame",{Name="ActiveUsersCountSlot",BackgroundTransparency=1,BorderSizePixel=0,Size=UDim2.fromOffset(15,22),LayoutOrder=2,ZIndex=z+3,Parent=row})
    local count=Create("TextLabel",{Name="ActiveUsersCount",BackgroundTransparency=1,Text="—",TextColor3=Theme.Text,Font=Fonts.Medium,TextSize=15,TextScaled=true,TextXAlignment=Enum.TextXAlignment.Left,Position=UDim2.fromOffset(0,-2),Size=UDim2.new(1,0,1,0),TextYAlignment=Enum.TextYAlignment.Center,ZIndex=z+3,Parent=countSlot},{Create("UITextSizeConstraint",{MinTextSize=10,MaxTextSize=15})})
    local caption=Create("TextLabel",{Name="ActiveUsersCaption",BackgroundTransparency=1,Text="Active Users",TextColor3=Theme.SubText,Font=Fonts.Regular,TextSize=10,Position=UDim2.fromOffset(6,34),Size=UDim2.new(1,-12,0,13),ZIndex=z+3,Parent=footer})
    count:SetAttribute("DendriteNoTranslate",true);caption:SetAttribute("DendriteNoTranslate",true)
    local status={Online=false,Frame=footer,_playing=false}
    function status:SyncMotion()
        local visible=self.Online and not self._destroyed and footer.Parent~=nil;local current=footer
        while visible and current do
            if current:IsA("GuiObject") and current.Visible==false or current:IsA("ScreenGui") and current.Enabled==false then visible=false end
            current=current.Parent
        end
        if visible==self._playing then return end;self._playing=visible
        for _,spark in ipairs(sparks) do spark.Visible=visible end
        for _,tween in ipairs(motion) do if visible then tween:Play() elseif tween.Pause then tween:Pause() elseif tween.Cancel then tween:Cancel() end end
    end
    function status:ApplyTheme()
        if self._destroyed or not footer.Parent then return end
        divider.BackgroundColor3=Theme.Stroke;count.TextColor3=Theme.Text;count.Font=Fonts.Medium;caption.TextColor3=Theme.SubText;caption.Font=Fonts.Regular
        green=Theme.Accent;bright=Theme.Accent:Lerp(Theme.Text,0.28)
        local ink=self.Online and green or Theme.SubText;core.BackgroundColor3=ink;halo.BackgroundColor3=ink;nucleus.BackgroundColor3=self.Online and bright or Theme.SubText
        for _,branch in ipairs(branches) do branch.BackgroundColor3=ink end
        for _,spark in ipairs(sparks) do spark.BackgroundColor3=bright end
        countSlot.Size=UDim2.fromOffset(math.clamp(TextService:GetTextSize(count.Text,15,Fonts.Medium,Vector2.new(1000,24)).X+2,15,56),22)
        self:SyncMotion()
    end
    function status:Set(value,online)
        if self._destroyed or not footer.Parent then return end
        self.Online=online==true and type(value)=="number" and value>=0 and value<math.huge and value==math.floor(value)
        local display=self.Online and tostring(value) or "—"
        if count.Text~=display then count.Text=display;count.TextTransparency=0.25;T(count,0.18,{TextTransparency=0}):Play() end
        self:ApplyTheme()
    end
    function status:Destroy() if self._destroyed then return end;self._destroyed=true;for _,tween in ipairs(motion) do tween:Cancel() end end
    if self._connect then
        for _,surface in ipairs({body,self._rootFrame}) do if surface then self:_connect(surface:GetPropertyChangedSignal("Visible"),function() status:SyncMotion() end) end end
        if footer.Destroying then self:_connect(footer.Destroying,function() status:Destroy() end) end
    end
    status:ApplyTheme();window._activeUsersFooter=status
    return status
end

function Library:_captureExtraConfigState()
    local window=self._activeWindow;local chat=window and window._globalChat
    if not chat then for _,value in ipairs(self._globalChats or {}) do if not value._destroyed then chat=value;break end end end
    local settings=chat and {HiddenMode=chat.HiddenMode==true,NotifySound=chat.NotifySoundEnabled~=false,AdminBadge=chat.AdminBadge~=false} or self._chatConfigState
    local mascot=window and window._mascot
    return {chat=settings,mascot=mascot and mascot:GetSeat() or self._mascotSeatConfig}
end
function Library:_applyExtraConfigState(value)
    if type(value)~="table" then return end
    if type(value.chat)=="table" then
        local settings={};for _,key in ipairs({"HiddenMode","NotifySound","AdminBadge"}) do if type(value.chat[key])=="boolean" then settings[key]=value.chat[key] end end
        self._chatConfigState=settings
        for _,chat in ipairs(self._globalChats or {}) do if not chat._destroyed then chat:ApplyConfig(settings) end end
    end
    if type(value.mascot)=="table" then
        self._mascotSeatConfig=value.mascot
        local mascot=self._activeWindow and self._activeWindow._mascot
        if mascot then mascot:RestoreSeat(value.mascot) end
    end
end

function Library:CreateLibrary(opts)

    if self._singletonRoot and self._singletonRoot.Parent then
        pcall(function() self:Unload() end)
    end
    
    self._searchEntries = {}
    
    self.Flags = {}

    self._pendingConfig = {}
    self._configLoadRequested = false
    self._configSession = (self._configSession or 0) + 1
    self._configRegistrationVersion = 0
    self._autoLoadAttempted = false
    self._autoLoadQueued = nil
    self._autoLoadState = "Initializing"
    self._autoLoadError = nil
    self._autoLoadSelected = nil
    self._runAutoLoad = nil
    self._loadedConfigName = nil
    self._configLoadGeneration = (self._configLoadGeneration or 0) + 1
    self._unloaded = false
    
    self:InitializeKeybindList()
    opts = opts or {}
    local title = tostring(opts.Name or "Dendrite UI")
    local libraryName = tostring(opts.LibraryName or "Dendrite UI")
    local titleMode = tostring(opts.TitleMode or "Static"):lower() 
    
    
    local Config = {}
    local lastConfigSaveTime = 0
    do
    local Base = sanitize(libraryName)
    local DIR = tostring(opts.ConfigFolder or Library.ConfigFolder or Base)

                local gw = (type(writefile) == "function") and writefile or nil
        local gr = (type(readfile) == "function") and readfile or nil
        local gd = (type(delfile) == "function") and delfile or nil
        local gif = (type(isfolder) == "function") and isfolder or nil
        local gmf = (type(makefolder) == "function") and makefolder or nil
        local glf = (type(listfiles) == "function") and listfiles or nil

        local CONFIG_ROOT = DIR .. "/Configs"
        local function resolveGameConfigFolder()
            local universeId = tonumber(game.GameId) or 0
            local identity = universeId > 0 and ("u" .. tostring(universeId)) or ("p" .. tostring(game.PlaceId))
            local suffix = "__" .. identity
            if gr then
                local ok, registry = pcall(function() return HttpService:JSONDecode(gr(CONFIG_ROOT .. "/__games.json")) end)
                local saved = ok and type(registry) == "table" and registry[identity]
                if type(saved) == "string" and saved:sub(-#suffix) == suffix and not saved:find("[/\\]") then
                    return CONFIG_ROOT .. "/" .. saved
                end
            end
            if glf then
                local ok, entries = pcall(glf, CONFIG_ROOT)
                if ok and type(entries) == "table" then
                    table.sort(entries)
                    for _, entry in ipairs(entries) do
                        local name = tostring(entry):match("([^/\\]+)[/\\]*$")
                        if name and name:sub(-#suffix) == suffix then
                            local path = CONFIG_ROOT .. "/" .. name
                            local isDirectory, exists = true, true
                            if gif then isDirectory, exists = pcall(gif, path) end
                            if isDirectory and exists then return path end
                        end
                    end
                end
            end
            Library._configGameNames = Library._configGameNames or {}
            local name = Library._configGameNames[identity]
            if not name and universeId > 0 then
                pcall(function()
                    local response = HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games?universeIds=" .. tostring(universeId)))
                    local info = type(response) == "table" and type(response.data) == "table" and response.data[1]
                    if info and tonumber(info.id) == universeId and type(info.name) == "string" and info.name ~= "" then
                        name = info.name
                    end
                end)
            end
            if not name then
                pcall(function() name = SRV("MarketplaceService"):GetProductInfo(game.PlaceId).Name end)
            end
            name = sanitize(name or "Game"):sub(1, 80)
            if name == "" then name = "Game" end
            Library._configGameNames[identity] = name
            return CONFIG_ROOT .. "/" .. name .. suffix
        end
        local GAME_CONFIG_DIR = resolveGameConfigFolder()

        
        Library._memConfig = Library._memConfig or { files = {}, meta = {} }
        local function memEnsure()
            local key = GAME_CONFIG_DIR
            Library._memConfig.files[key] = Library._memConfig.files[key] or {}
            Library._memConfig.meta[key] = Library._memConfig.meta[key] or {}
            return key
        end

        local MEM_MODE = nil
                local SessionIndex = {}
        local function sessionAdd(name) SessionIndex[name] = true end
        local function sessionRemove(name) SessionIndex[name] = nil end
        local function sessionList()
            local out = {}
            for n in pairs(SessionIndex) do table.insert(out, n) end
            table.sort(out)
            return out
        end

        local function ensureFolders()
            if not gmf then return end
            for _, path in ipairs({DIR, CONFIG_ROOT, GAME_CONFIG_DIR}) do
                local ok, exists = false, false
                if gif then ok, exists = pcall(gif, path) end
                if not ok or not exists then pcall(gmf, path) end
            end
            if gw and gr then
                pcall(function()
                    local registry = {}
                    local ok, decoded = pcall(function() return HttpService:JSONDecode(gr(CONFIG_ROOT .. "/__games.json")) end)
                    if ok and type(decoded) == "table" then registry = decoded end
                    local leaf = GAME_CONFIG_DIR:match("([^/\\]+)$")
                    local identity = leaf and leaf:match("__(%a%d+)$")
                    if identity and registry[identity] ~= leaf then
                        registry[identity] = leaf
                        gw(CONFIG_ROOT .. "/__games.json", HttpService:JSONEncode(registry))
                    end
                end)
            end
        end

        local function atomicWrite(path, content)
            if not gw or not gr then error("No filesystem write support") end
            local tmp = path .. ".tmp"
            pcall(function()
                gw(tmp, content)
                if gr(tmp) ~= content then error("Temporary config verification failed") end
            end)
            gw(path, content)
            if gr(path) ~= content then
                error("Config write verification failed: " .. tostring(path))
            end
            if gd then pcall(gd, tmp) end
        end

        
        local function serialize(v)
            local t = typeof(v)
            if t == "Color3" then
                return {__t = "c3", r = v.R, g = v.G, b = v.B}
            elseif t == "EnumItem" then
                local ok, enumName = pcall(function() return v.EnumType and v.EnumType.Name end)
                local ok2, vname = pcall(function() return v.Name end)
                return {__t = "enumitem", e = (ok and enumName) or "", v = (ok2 and vname) or tostring(v)}
            elseif t == "Enum" then
                local ok, en = pcall(function() return v.Name end)
                return {__t = "enum", e = (ok and en) or tostring(v)}
            elseif t == "UDim2" then
                return {__t = "ud2", x = {v.X.Scale, v.X.Offset}, y = {v.Y.Scale, v.Y.Offset}}
            elseif t == "Vector2" then
                return {__t = "v2", x = v.X, y = v.Y}
            elseif t == "Instance" then
                local okc, cls = pcall(function() return v.ClassName end)
                local okn, nm = pcall(function() return v.Name end)
                return {__t = "instance", class = (okc and cls) or "", name = (okn and nm) or ""}
            elseif t == "table" then
                local out = {}
                for k, val in pairs(v) do
                    local ok, s = pcall(function() return serialize(val) end)
                    if ok then out[k] = s else out[k] = tostring(val) end
                end
                return out
            else
                return v
            end
        end
        local function deserialize(v)
            if type(v) ~= "table" then return v end
            if v.__t == "c3" then return Color3.new(tonumber(v.r) or 1, tonumber(v.g) or 1, tonumber(v.b) or 1) end
            if v.__t == "enumitem" then
                if v.e and v.v then
                    local ok, val = pcall(function()
                        if Enum[v.e] and Enum[v.e][v.v] then return Enum[v.e][v.v] end
                    end)
                    if ok and val then return val end
                end
                return v.v
            end
            if v.__t == "enum" then
                if v.e then
                    local ok, val = pcall(function() return Enum[v.e] end)
                    if ok and val then return val end
                end
                return v.e
            end
            if v.__t == "ud2" and v.x and v.y then return UDim2.new(tonumber(v.x[1]) or 0, tonumber(v.x[2]) or 0, tonumber(v.y[1]) or 0, tonumber(v.y[2]) or 0) end
            if v.__t == "v2" then return Vector2.new(tonumber(v.x) or 0, tonumber(v.y) or 0) end
            if v.__t == "instance" then return nil end
            local out = {}
            for k, val in pairs(v) do out[k] = deserialize(val) end
            return out
        end

        
        
        pcall(function()
            rawset(_G, "serialize", serialize)
            rawset(_G, "deserialize", deserialize)
        end)
        Library._serialize = serialize
        Library._deserialize = deserialize

    
    local function configsFolder() return GAME_CONFIG_DIR end
    local function filePath(name) return configsFolder() .. "/" .. sanitize(name) .. ".json" end
    function Config.GetFolder() return configsFolder() end
    function Config.IsPersistent() Config.Ensure(); return MEM_MODE == false end
    local function readConfigIndex()
        local ok, result = pcall(function()
            return HttpService:JSONDecode(gr(configsFolder() .. "/__index.json"))
        end)
        if ok and type(result) == "table" then return result end
        return {}
    end
    local function writeConfigIndex(index)
        return pcall(function()
            atomicWrite(configsFolder() .. "/__index.json", HttpService:JSONEncode(index))
        end)
    end

        function Config.Ensure()
            if MEM_MODE ~= nil then return end
            MEM_MODE = not (gw and gr)
            if not MEM_MODE then
                pcall(ensureFolders)
            else
                memEnsure()
            end
        end

        
        function Config.RecordSave(name)
            Config.Ensure()
            local s = sanitize(name or "")
            if s == "" then return end
            
            sessionAdd(s)
            if MEM_MODE then
                local key = memEnsure()
                Library._memConfig.meta[key] = Library._memConfig.meta[key] or {}
                Library._memConfig.meta[key][s] = { lastModified = os.time() }
                return true
            end
            local ok, obj = pcall(function() return HttpService:JSONDecode(gr(filePath(s))) end)
            if not ok or type(obj) ~= "table" then return false end
            local index = readConfigIndex()
            index[s] = type(obj.metadata) == "table" and obj.metadata or {}
            return writeConfigIndex(index)
        end

        function Config.ClearMeta(name)
            Config.Ensure()
            local s = sanitize(name or "")
            if s == "" then return end
            sessionRemove(s)
            if MEM_MODE then
                local key = memEnsure()
                if Library._memConfig.meta[key] then Library._memConfig.meta[key][s] = nil end
            else
                local index = readConfigIndex()
                index[s] = nil
                writeConfigIndex(index)
            end
        end

        function Config.Save(name, data, autoLoad)
            Config.Ensure()
            local s = sanitize(name or "")
            if s == "" then return false end
            
            
            local controlsTbl = {}
            
            local snapshot = data
            if not snapshot then
                snapshot = {}
                for id, c in pairs(Library._controls) do
                    if c and c.Get and not (c._skipConfig == true or c._isThemeControl == true) then
                        local ok, val = pcall(function() return c:Get() end)
                        if not ok then
                            val = nil
                        else
                            
                            if type(c) == 'table' and c._slots then
                                local colors = val
                                if type(colors) ~= 'table' then colors = { colors } end
                                local rainbowFlags, pulseFlags, hueOffsets, pulseHueOffsets = {}, {}, {}, {}
                                for i = 1, #(c._slots or {}) do
                                    local slot = c._slots[i]
                                    rainbowFlags[i] = slot and (slot.rainbow == true) or false
                                    pulseFlags[i] = slot and (slot.pulse == true) or false
                                    hueOffsets[i] = slot and (slot.hueOffset or 0) or 0
                                    pulseHueOffsets[i] = slot and (slot.pulseHueOffset or 0) or 0
                                end
                                snapshot[id] = { __ctrl = "Colorpicker", colors = colors, rainbow = rainbowFlags, pulse = pulseFlags, hueOffsets = hueOffsets, pulseHueOffsets = pulseHueOffsets }
                            elseif c.GetMode and not c.GetToggle then
                                snapshot[id] = { __ctrl = "Keybind", Key = val or false, Mode = c:GetMode() }
                            elseif c.GetToggle and type(val) == "table" then
                                snapshot[id] = { Key = val.Key or false, Toggle = val.Toggle, Mode = val.Mode }
                            else
                                snapshot[id] = val
                            end
                        end
                    end
                end
            end
            
            for id, val in pairs(snapshot or {}) do
                local skipTheme = (Library._controls[id] and (Library._controls[id]._skipConfig == true or Library._controls[id]._isThemeControl == true))
                if not skipTheme then
                    if type(val) == 'table' and (val.__ctrl == 'Colorpicker' or (Library._controls[id] and Library._controls[id]._slots)) then
                        local cp = { __ctrl = 'Colorpicker', slots = {} }
                    
                    local rawSlots = nil
                    if type(val.slots) == 'table' then
                        rawSlots = val.slots
                    elseif type(val.colors) == 'table' then
                        rawSlots = {}
                        for i=1,#val.colors do rawSlots[i] = { color = val.colors[i], rainbow = (val.rainbow and val.rainbow[i]) or false, pulse = (val.pulse and val.pulse[i]) or false, hueOffset = (val.hueOffsets and val.hueOffsets[i]) or 0, pulseHueOffset = (val.pulseHueOffsets and val.pulseHueOffsets[i]) or 0 } end
                    elseif Library._controls[id] and Library._controls[id]._slots then
                        rawSlots = {}
                        for i=1,#Library._controls[id]._slots do
                            local slot = Library._controls[id]._slots[i]
                            rawSlots[i] = { color = (slot and slot.color) or nil, rainbow = slot and slot.rainbow or false, pulse = slot and slot.pulse or false, hueOffset = slot and slot.hueOffset or 0, pulseHueOffset = slot and slot.pulseHueOffset or 0 }
                        end
                    end
                    if rawSlots then
                        for i=1,#rawSlots do
                            local rs = rawSlots[i]
                            local okc, serColor = pcall(function() return serialize((rs and rs.color) or Theme.Accent) end)
                            if not okc then serColor = serialize(Theme.Accent) end
                            cp.slots[i] = { color = serColor, rainbow = rs and (rs.rainbow == true) or false, pulse = rs and (rs.pulse == true) or false, hueOffset = tonumber(rs and rs.hueOffset) or 0, pulseHueOffset = tonumber(rs and rs.pulseHueOffset) or 0 }
                        end
                    end
                        controlsTbl[id] = cp
                    else
                        local ok, ser = pcall(function() return serialize(val) end)
                        if ok then
                            controlsTbl[id] = ser
                        else
                            local safeString = nil
                            pcall(function() safeString = tostring(val) end)
                            controlsTbl[id] = safeString
                        end
                    end
                end
            end
            
            local stamp = os.time()
            pcall(function() stamp = DateTime.now().UnixTimestampMillis / 1000 end)
            stamp = math.max(stamp, lastConfigSaveTime + 0.001)
            local meta = { name = s, lastModified = stamp, savedAt = stamp, autoLoad = false }
            if type(autoLoad) == "boolean" then
                meta.autoLoad = autoLoad
            else
                meta.autoLoad = Config.GetAutoLoad(s) == true
            end
            pcall(function() meta.path = filePath(s) end)
            
            local orderedControls = {}
            do
                local keys = {}
                for k in pairs(controlsTbl) do table.insert(keys, k) end
                table.sort(keys)
                for _, k in ipairs(keys) do orderedControls[k] = controlsTbl[k] end
            end
            local libraryInfo = {}
            pcall(function()
                
                local winSize, winPos = nil, nil
                if root then
                    winSize = root.Size
                    winPos = root.Position
                else
                    if Library and Library._librarySize then winSize = Library._librarySize end
                    if Library and Library._libraryPosition then winPos = Library._libraryPosition end
                end
                if not winSize then winSize = UDim2.new(0,0,0,0) end
                if not winPos then winPos = UDim2.new(0,0,0,0) end
                
                local saveSize = (Library and Library._librarySize) or winSize
                local savePos = (Library and Library._libraryPosition) or winPos
                
                pcall(function()
                    if Library and Library._rootFrame then
                        saveSize = Library._rootFrame.Size or saveSize
                        savePos  = Library._rootFrame.Position or savePos
                    end
                    libraryInfo.window = { size = serialize(saveSize), position = serialize(savePos) }
                end)
                
                do
                    local mf = nil
                    if Library and Library._keybindList then mf = Library._keybindList:FindFirstChild("MainFrame") end
                    if mf then
                        local kpos = mf.Position
                        local ksiz = mf.Size
                        pcall(function()
                            libraryInfo.keybindList = libraryInfo.keybindList or {}
                            libraryInfo.keybindList.position = { X = kpos.X.Scale or 0, XOffset = kpos.X.Offset or 0, Y = kpos.Y.Scale or 0, YOffset = kpos.Y.Offset or 0 }
                            libraryInfo.keybindList.size = serialize(ksiz)
                        end)
                    elseif Library and Library._keybindListPosition then
                        local k = Library._keybindListPosition
                        pcall(function()
                            libraryInfo.keybindList = { position = { X = k.X or 0, XOffset = k.XOffset or 0, Y = k.Y or 0, YOffset = k.YOffset or 0 } }
                            if Library._keybindListSize then libraryInfo.keybindList.size = serialize(Library._keybindListSize) end
                        end)
                    end
                end
                do
                    local rf = nil
                    if Library and Library._radar then rf = Library._radar:FindFirstChild("MainFrame") end
                    if rf then
                        local rpos = rf.Position
                        local rsiz = rf.Size
                        pcall(function()
                            libraryInfo.radar = libraryInfo.radar or {}
                            libraryInfo.radar.position = { X = rpos.X.Scale or 0, XOffset = rpos.X.Offset or 0, Y = rpos.Y.Scale or 0, YOffset = rpos.Y.Offset or 0 }
                            libraryInfo.radar.size = serialize(rsiz)
                        end)
                    elseif Library and Library._radarPosition then
                        local r = Library._radarPosition
                        pcall(function()
                            libraryInfo.radar = { position = { X = r.X or 0, XOffset = r.XOffset or 0, Y = r.Y or 0, YOffset = r.YOffset or 0 } }
                            if Library._radarSize then libraryInfo.radar.size = serialize(Library._radarSize) end
                        end)
                    end
                end
                if Library and Library._watermarkPosition then
                    pcall(function() libraryInfo.watermark = Library._watermarkPosition end)
                end
                
                do
                    local cont = nil
                    if Library and Library._mobileToggleContainer then cont = Library._mobileToggleContainer end
                    if not cont and RootGui then cont = RootGui:FindFirstChild("MobileToggleContainer") end
                    if cont then
                        local mp = cont.Position
                        pcall(function()
                            libraryInfo.mobileToggle = { X = mp.X.Scale or 0, XOffset = mp.X.Offset or 0, Y = mp.Y.Scale or 0, YOffset = mp.Y.Offset or 0 }
                        end)
                    elseif Library and Library._mobileTogglePosition then
                        local m = Library._mobileTogglePosition
                        pcall(function()
                            libraryInfo.mobileToggle = { X = m.X or 0, XOffset = m.XOffset or 0, Y = m.Y or 0, YOffset = m.YOffset or 0 }
                        end)
                    end
                end

                
                do
                    local wf = Library and Library._watermarkFrame
                    if wf then
                        local wp = wf.Position
                        pcall(function()
                            libraryInfo.watermark = { X = wp.X.Scale or 0, XOffset = wp.X.Offset or 0, Y = wp.Y.Scale or 0, YOffset = wp.Y.Offset or 0 }
                        end)
                    elseif Library and Library._watermarkPosition then
                        pcall(function() libraryInfo.watermark = Library._watermarkPosition end)
                    end
                end

                
                local function clone(v)
                    if type(v) ~= 'table' then return v end
                    local o = {}
                    for k,val in pairs(v) do o[k] = clone(val) end
                    return o
                end
                local layout = {}
                layout.window = clone(libraryInfo.window)
                layout.keybindList = clone(libraryInfo.keybindList)
                layout.radar = clone(libraryInfo.radar)
                layout.mobileToggle = clone(libraryInfo.mobileToggle)
                layout.watermark = clone(libraryInfo.watermark)
                libraryInfo.layout = layout
            end)
            if Library and Library._captureExtraConfigState then
                local ok,extra=pcall(Library._captureExtraConfigState,Library)
                if ok then libraryInfo.chat=extra.chat;libraryInfo.mascot=extra.mascot end
            end
            local payload = { controls = orderedControls, metadata = meta, library = libraryInfo }

            if MEM_MODE then
                local key = memEnsure()
                Library._memConfig.files[key][s] = payload
                lastConfigSaveTime = stamp
                if not Config.RecordSave(s) then return false end
                return true
            end
            
            local okj, json = pcall(function() return HttpService:JSONEncode(payload) end)
            if not okj or type(json) ~= "string" then
                return false
            end

            local path = filePath(s)
            if gif and gmf then pcall(ensureFolders) end
            local okw, err = pcall(function() atomicWrite(path, json) end)
            if not okw then
                warn("Dendrite: config write failed at " .. path .. ": " .. tostring(err))
                return false
            end
            sessionAdd(s)
            lastConfigSaveTime = stamp
            if not Config.RecordSave(s) then return false end
            return true
        end

        function Config.Load(name)
            Config.Ensure()
            local s = sanitize(name or "")
            if s == "" then return nil end
            if MEM_MODE then
                local key = memEnsure()
                local t = Library._memConfig.files[key][s]
                if type(t) == "table" then
                    local out = {}
                    if type(t.controls) == "table" then
                        for k, v in pairs(t.controls) do
                            if type(v) == 'table' and v.__ctrl == 'Colorpicker' and type(v.slots) == 'table' then
                                local cp = { __ctrl = 'Colorpicker', colors = {}, rainbow = {}, pulse = {}, hueOffsets = {}, pulseHueOffsets = {} }
                                for i=1,#v.slots do
                                    local slot = v.slots[i]
                                    if type(slot) == 'table' then
                                        cp.colors[i] = deserialize(slot.color)
                                        cp.rainbow[i] = slot.rainbow == true
                                        cp.pulse[i] = slot.pulse == true
                                        cp.hueOffsets[i] = tonumber(slot.hueOffset) or 0
                                        cp.pulseHueOffsets[i] = tonumber(slot.pulseHueOffset) or 0
                                    else
                                        cp.colors[i] = deserialize(slot)
                                        cp.rainbow[i] = false
                                        cp.pulse[i] = false
                                        cp.hueOffsets[i] = 0
                                        cp.pulseHueOffsets[i] = 0
                                    end
                                end
                                out[k] = cp
                            else
                                out[k] = deserialize(v)
                            end
                        end
                    elseif type(t.values) == "table" then
                        for k, v in pairs(t.values) do out[k] = deserialize(v) end
                    end
                    out.__library = t.library
                    sessionAdd(s)
                    return out
                end
                return nil
            end
            local path = filePath(s)
            local ok, raw = pcall(function() return gr(path) end)
            if ok and type(raw) == "string" and #raw > 0 then
                local okj, dec = pcall(function() return HttpService:JSONDecode(raw) end)
                if okj and type(dec) == "table" then
                            local out = {}
                            
                    if type(dec.controls) == "table" then
                        for k, v in pairs(dec.controls) do
                            if type(v) == 'table' and v.__ctrl == 'Colorpicker' and type(v.slots) == 'table' then
                                local cp = { __ctrl = 'Colorpicker', colors = {}, rainbow = {}, pulse = {}, hueOffsets = {}, pulseHueOffsets = {} }
                                for i=1,#v.slots do
                                    local slot = v.slots[i]
                                    if type(slot) == 'table' then
                                        cp.colors[i] = deserialize(slot.color)
                                        cp.rainbow[i] = slot.rainbow == true
                                        cp.pulse[i] = slot.pulse == true
                                        cp.hueOffsets[i] = tonumber(slot.hueOffset) or 0
                                        cp.pulseHueOffsets[i] = tonumber(slot.pulseHueOffset) or 0
                                    else
                                        cp.colors[i] = deserialize(slot)
                                        cp.rainbow[i] = false
                                        cp.pulse[i] = false
                                        cp.hueOffsets[i] = 0
                                        cp.pulseHueOffsets[i] = 0
                                    end
                                end
                                out[k] = cp
                            else
                                out[k] = deserialize(v)
                            end
                        end
                        out.__library = dec.library or (type(dec.library) == 'table' and type(dec.library.layout) == 'table' and dec.library) or nil
                        sessionAdd(s)
                        return out
                    elseif type(dec.values) == "table" then
                        for k, v in pairs(dec.values) do out[k] = deserialize(v) end
                        out.__library = dec.library or (type(dec.library) == 'table' and type(dec.library.layout) == 'table' and dec.library) or nil
                        sessionAdd(s)
                        return out
                    end
                end
            end
            return nil
        end

        function Config.List()
            Config.Ensure()
            local names, found = {}, {}
            local function add(name)
                if type(name) ~= "string" or name == "" or name:sub(1,2) == "__" or found[name] then return end
                found[name] = true
                names[#names+1] = name
            end
            if MEM_MODE then
                local key = memEnsure()
                for name, value in pairs(Library._memConfig.files[key]) do
                    if type(value) == "table" and not (value.metadata and value.metadata.__deleted) then add(name) end
                end
            else
                local candidates = readConfigIndex()
                for name in pairs(SessionIndex) do candidates[name] = true end
                if glf then
                    local ok, paths = pcall(glf, configsFolder())
                    if ok and type(paths) == "table" then
                        for _, path in ipairs(paths) do
                            local leaf = tostring(path):match("([^/\\]+)$")
                            local name = leaf and leaf:match("^(.-)%.[jJ][sS][oO][nN]$")
                            if name then candidates[name] = true end
                        end
                    end
                end
                for name in pairs(candidates) do
                    if type(name) == "string" and name:sub(1,2) ~= "__" then
                        local ok, obj = pcall(function() return HttpService:JSONDecode(gr(filePath(name))) end)
                        if ok and type(obj) == "table" and not (type(obj.metadata) == "table" and obj.metadata.__deleted) then add(name) end
                    end
                end
            end
            table.sort(names)
            return names
        end

        function Config.Delete(name)
            Config.Ensure()
            local s = sanitize(name or "")
            if s == "" then return end
            if MEM_MODE then
                local key = memEnsure()
                Library._memConfig.files[key][s] = nil
                Config.ClearMeta(s)
                return
            end
            local path = filePath(s)

            local function tombstone(p)
                if not gw then return end
                local payload = { metadata = { __deleted = true, name = s, lastModified = os.time() }, controls = {} }
                local okj, json = pcall(function() return HttpService:JSONEncode(payload) end)
                if okj and type(json) == "string" then
                    pcall(function() gw(p, json) end)
                else
                    pcall(function() gw(p, "{}") end)
                end
            end

            local function tryDelete(p)
                if not p or p == "" then return end
                if gd then
                    pcall(function() gd(p) end)
                    if p:find("/", 1, true) then
                        pcall(function() gd((p:gsub("/", "\\"))) end)
                    elseif p:find("\\", 1, true) then
                        pcall(function() gd((p:gsub("\\", "/"))) end)
                    end
                else
                    tombstone(p)
                    if p:find("/", 1, true) then tombstone((p:gsub("/", "\\"))) end
                end
            end

            tryDelete(path)
            sessionRemove(s)
            pcall(function() Config.ClearMeta(s) end)
        end

        function Config.SetAutoLoad(name, on)
            Config.Ensure()
            local s = sanitize(name or "")
            if s == "" then return false end
            if MEM_MODE then
                local key = memEnsure()
                local t = Library._memConfig.files[key][s]
                if type(t) ~= "table" then return false end
                if type(t.metadata) ~= "table" then t.metadata = {} end
                t.metadata.autoLoad = on == true
                Library._memConfig.files[key][s] = t
                return true
            end
            local path = filePath(s)
            local ok, raw = pcall(function() return gr(path) end)
            if not ok or type(raw) ~= "string" or #raw == 0 then return false end
            local decoded, obj = pcall(function() return HttpService:JSONDecode(raw) end)
            if not decoded or type(obj) ~= "table" then return false end
            if type(obj.metadata) ~= "table" then obj.metadata = {} end
            obj.metadata.autoLoad = on == true
            local okj, json = pcall(function() return HttpService:JSONEncode(obj) end)
            if not okj then return false end
            local written = pcall(atomicWrite, path, json)
            if not written then return false end
            return Config.RecordSave(s)
        end

        function Config.GetAutoLoad(name)
            Config.Ensure()
            local s = sanitize(name or "")
            if s == "" then return false end
            if MEM_MODE then
                local key = memEnsure()
                local t = Library._memConfig.files[key][s]
                return type(t) == "table" and t.metadata and t.metadata.autoLoad == true
            end
            local path = filePath(s)
            local ok, raw = pcall(function() return gr(path) end)
            if ok and type(raw) == "string" and #raw > 0 then
                local okj, dec = pcall(function() return HttpService:JSONDecode(raw) end)
                if okj and type(dec) == "table" and type(dec.metadata) == "table" then return dec.metadata.autoLoad == true end
            end
            return false
        end

        function Config.MostRecentAutoLoad()
            Config.Ensure()
            if MEM_MODE then
                local newest, best
                local key = memEnsure()
                for name, t in pairs(Library._memConfig.files[key] or {}) do
                    if type(t) == "table" and type(t.metadata) == "table" and t.metadata.autoLoad == true and not t.metadata.__deleted then
                        local ts = tonumber(t.metadata.savedAt or t.metadata.lastModified or 0) or 0
                        if not newest or ts > newest or (ts == newest and name > best) then newest, best = ts, name end
                    end
                end
                return best
            end
            local list = Config.List()
            local newest, best
            for _, name in ipairs(list) do
                local ok, raw = pcall(function() return gr(filePath(name)) end)
                if ok and type(raw) == "string" and #raw > 0 then
                    local okj, dec = pcall(function() return HttpService:JSONDecode(raw) end)
                    if okj and type(dec) == "table" and type(dec.metadata) == "table" and dec.metadata.autoLoad == true and not dec.metadata.__deleted then
                        local ts = tonumber(dec.metadata.savedAt or dec.metadata.lastModified or 0) or 0
                        if not newest or ts > newest or (ts == newest and name > best) then newest, best = ts, name end
                    end
                end
            end
            return best
        end
    end
    
    
    local screenGuiName = sanitize(libraryName)

    pcall(function()
        local reg = rawget(_G, "__DENDRITE_ACTIVE_LIBS")
        if type(reg) ~= "table" then reg = {}; rawset(_G, "__DENDRITE_ACTIVE_LIBS", reg) end
        local old = reg[screenGuiName]
        if old and old ~= self and type(old.Unload) == "function" then
            pcall(function() old:Unload() end)
        end
        reg[screenGuiName] = self
    end)
    
    for _, child in ipairs(CoreGui:GetChildren()) do
        if child:IsA("ScreenGui") and child.Name == screenGuiName then
            pcall(function() child:Destroy() end)
        end
    end
    local RootGui = Create("ScreenGui", {Name = screenGuiName, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 999999, Parent = CoreGui})
    self._screenGuiName = screenGuiName
    self._rootGui = RootGui
    local autoDevice = opts.AutoDeviceCheck == true
    local forceShowMobileBtn = opts.ShowMobileButton == true
    local size = opts.Size or UDim2.fromOffset(600, 540)
    
    pcall(function()
        local ls = Library and Library._librarySize
        if ls then
            if type(ls) == 'table' and ls.X and ls.Y then
                
                size = UDim2.new(ls.X or 0, ls.XOffset or 0, ls.Y or 0, ls.YOffset or 0)
            else
                size = ls
            end
        end
    end)
    local closeCb = opts.CloseCallback
    local Window = { Name = title, _categories = {}, _selectedCategory = nil, _sidebarWidth = 120 }
    local z = 100
    local rootStroke = Create("UIStroke", {Color = Theme.Stroke, Thickness = 1, Transparency = 0.3})
        local isMobile = (UserInputService.TouchEnabled and not UserInputService.MouseEnabled) or (UserInputService.KeyboardEnabled == false)
    if isMobile and autoDevice then
        size = UDim2.fromOffset(math.clamp(size.X.Offset, 480, 560), math.clamp(size.Y.Offset, 360, 420))
    end
    local showMobileBtn = isMobile or forceShowMobileBtn
    local root = Create("Frame", {Name = "Window", Size = size, BackgroundColor3 = Theme.Panel, BorderSizePixel = 0, Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = z, Parent = RootGui}, {
        rootStroke,
        
        Create("UICorner", {CornerRadius = UDim.new(0,12)})
    })
    Window._mascotTargets={{Frame=root,Kind="window"}}
    self._singletonRoot = root
    self._rootFrame = root
    
    pcall(function()
        if Library then
            Library._librarySize = root.Size
            Library._libraryPosition = root.Position
        end
    end)
    
    pcall(function()
        if Library and Library._librarySize then
            local ok, ls = pcall(function() return Library._librarySize end)
            if ok and ls then
                pcall(function() root.Size = (type(ls) == 'table' and (ls.__t == 'ud2' and UDim2.new(ls.x[1] or 0, ls.x[2] or 0, ls.y[1] or 0, ls.y[2] or 0) or (ls.X and UDim2.new(ls.X or 0, ls.XOffset or 0, ls.Y or 0, ls.YOffset or 0))) or ls) end)
            end
        end
        if Library and Library._libraryPosition then
            local ok2, lp = pcall(function() return Library._libraryPosition end)
            if ok2 and lp then
                pcall(function() root.Position = (type(lp) == 'table' and (lp.__t == 'ud2' and UDim2.new(lp.x[1] or 0, lp.x[2] or 0, lp.y[1] or 0, lp.y[2] or 0) or (lp.X and UDim2.new(lp.X or 0, lp.XOffset or 0, lp.Y or 0, lp.YOffset or 0))) or lp) end)
            end
        end
    end)

    
        local header = Create("Frame", {Name = "Header", Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = Theme.Panel, BorderSizePixel = 0, ZIndex = z + 1, Parent = root}, {
        Create("UIStroke", {Color = Theme.Stroke, Thickness = 1, Transparency = 0.25}),
        Create("UICorner", {CornerRadius = UDim.new(0,12)})
    })
    
    local titleLabel = Create("TextLabel", {BackgroundTransparency = 1, Size = UDim2.new(1, -160, 1, 0), Position = UDim2.fromOffset(12, 0), Text = title:upper(), TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, Font = Fonts.Bold, TextSize = 16, ZIndex = z + 2, Parent = header})
    pcall(function() titleLabel:SetAttribute("DendriteNoTranslate", true) end)
    if titleMode == "type" then
        task.spawn(function()
            local function animateText(display, text, delay)
                if not display then return end
                local animatedRandom = "1234567890"
                for i = 1, #text do
                    local revealChar = text:sub(i, i)
                    local displayText = text:sub(1, i - 1)
                    for _ = 1, math.random(1, 6) do
                        local random = math.random(1, #animatedRandom)
                        local randomChar = animatedRandom:sub(random, random)
                        display.Text = displayText .. randomChar
                        task.wait(delay)
                    end
                    display.Text = displayText .. revealChar
                    task.wait(delay)
                end
                task.wait(5)
            end
            local upper = title:upper()
            while true do
                titleLabel.Text = ""
                animateText(titleLabel, upper, 0.045)
            end
        end)
    else
        titleLabel.Text = title:upper()
    end
    local btnCluster = Create("Frame", {BackgroundTransparency = 1, Size = UDim2.fromOffset(108, 32), Position = UDim2.new(1, -8, 0.5, 0), AnchorPoint = Vector2.new(1,0.5), Parent = header})
    local clusterLayout = Create("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0,4)}) clusterLayout.Parent = btnCluster
    local function makeHeaderBtn(iconChar)
        local b = Create("TextButton", {Size = UDim2.fromOffset(32,32), BackgroundColor3 = Theme.Button, AutoButtonColor = false, Text = iconChar, Font = Fonts.Medium, TextSize = 18, TextColor3 = Theme.Text, ZIndex = z + 3, Parent = btnCluster}, {
            Create("UICorner", {CornerRadius = UDim.new(0,5)}),
            Create("UIStroke", {Color = Theme.Stroke, Thickness = 1, Transparency = 0.3})
        })
        b.MouseEnter:Connect(function() T(b,0.12,{BackgroundColor3 = Theme.Hover}):Play() end)
        b.MouseLeave:Connect(function() T(b,0.12,{BackgroundColor3 = Theme.Button}):Play() end)
        return b
    end
    local closeBtn = makeHeaderBtn("X")
    local fsBtn = makeHeaderBtn("")
    local minBtn = makeHeaderBtn("–")
    pcall(function() closeBtn:SetAttribute("DendriteNoTranslate", true) end)
    pcall(function() fsBtn:SetAttribute("DendriteNoTranslate", true) end)
    pcall(function() minBtn:SetAttribute("DendriteNoTranslate", true) end)
    
    minBtn.LayoutOrder = 1 fsBtn.LayoutOrder = 2 closeBtn.LayoutOrder = 3
    
    local fsIcon = Create("Frame", {BackgroundTransparency = 1, Size = UDim2.fromOffset(16,16), AnchorPoint = Vector2.new(0.5,0.5), Position = UDim2.fromScale(0.5,0.5), Parent = fsBtn})
    local function makeCorner(ax, ay)
        local c = Create("Frame", {BackgroundTransparency = 1, Size = UDim2.fromOffset(7,7), AnchorPoint = Vector2.new(ax,ay), Position = UDim2.new(ax, ax==1 and -1 or 1, ay, ay==1 and -1 or 1), Parent = fsIcon})
    Create("Frame", {BackgroundColor3 = Theme.Text, BorderSizePixel = 0, Size = UDim2.fromOffset(7,2), Position = UDim2.new(ax==1 and 1 or 0, ax==1 and -7 or 0, ay==1 and 1 or 0, ay==1 and -2 or 0), Parent = c})
    Create("Frame", {BackgroundColor3 = Theme.Text, BorderSizePixel = 0, Size = UDim2.fromOffset(2,7), Position = UDim2.new(ax==1 and 1 or 0, ax==1 and -2 or 0, ay==1 and 1 or 0, ay==1 and -7 or 0), Parent = c})
        return c
    end
    local fsCorners = {makeCorner(0,0), makeCorner(1,0), makeCorner(0,1), makeCorner(1,1)}
    closeBtn.MouseEnter:Connect(function() T(closeBtn, 0.12, {BackgroundColor3 = Theme.Bad}):Play() end)
    closeBtn.MouseLeave:Connect(function() T(closeBtn, 0.16, {BackgroundColor3 = Theme.Button}):Play() end)
    closeBtn.MouseButton1Click:Connect(function()
        root.Visible = false
        if Library and Library._rainbowBus and Library._rainbowBus.conn then
            pcall(function() Library._rainbowBus.conn:Disconnect() end)
            Library._rainbowBus.conn = nil
            if type(Library._rainbowBus.listeners) == "table" then table.clear(Library._rainbowBus.listeners) end
        end
        if Library._globalRGBSync then
            Library._globalRGBSync.active = false
            Library._globalRGBSync.leader = nil
            Library._globalRGBSync.color = nil
            Library._globalRGBSync.phase = nil
            Library._globalRGBSync.s = nil
            Library._globalRGBSync.v = nil
            if type(Library._globalRGBSync.listeners) == "table" then table.clear(Library._globalRGBSync.listeners) end
        end
        if Library._globalPulseSync then
            Library._globalPulseSync.active = false
            Library._globalPulseSync.leader = nil
            Library._globalPulseSync.color = nil
            Library._globalPulseSync.phase = nil
            Library._globalPulseSync.s = nil
            Library._globalPulseSync.baseV = nil
            if type(Library._globalPulseSync.listeners) == "table" then table.clear(Library._globalPulseSync.listeners) end
        end
        if Library._globalColorpickerModeSync then
            Library._globalColorpickerModeSync.locked = false
            if type(Library._globalColorpickerModeSync.listeners) == "table" then table.clear(Library._globalColorpickerModeSync.listeners) end
        end
        if type(closeCb) == "function" then pcall(closeCb) end
    end)
    minBtn.MouseEnter:Connect(function() T(minBtn, 0.12, {BackgroundColor3 = Theme.Hover}):Play() end)
    minBtn.MouseLeave:Connect(function() T(minBtn, 0.12, {BackgroundColor3 = Theme.Button}):Play() end)
    fsBtn.MouseEnter:Connect(function() T(fsBtn, 0.12, {BackgroundColor3 = Theme.Hover}):Play() end)
    fsBtn.MouseLeave:Connect(function() T(fsBtn, 0.12, {BackgroundColor3 = Theme.Button}):Play() end)
    local minimized = false
    local fullscreen = false
    local windowStateChanging = false
    local stateTween = nil
    local normalSize, normalPos = root.Size, root.Position
    local childVisibility = {}

    local function cancelStateTween()
        if stateTween then
            pcall(function() stateTween:Cancel() end)
            stateTween = nil
        end
    end
    local function cacheAndHideChildren()
        childVisibility = {}
        for _, child in ipairs(root:GetChildren()) do
            if child ~= header and child:IsA("GuiObject") then
                childVisibility[child] = child.Visible
                child.Visible = false
            end
        end
    end
    local function restoreChildrenVisibility()
        for child, wasVisible in pairs(childVisibility) do
            if child and child.Parent == root and child:IsA("GuiObject") then
                child.Visible = (wasVisible == true)
            end
        end
        childVisibility = {}
    end

    local function persistNormalWindowState()
        pcall(function()
            if Library and root then
                Library._librarySize = normalSize
                Library._libraryPosition = normalPos
            end
        end)
    end

    local function tweenRoot(props, duration)
        cancelStateTween()
        stateTween = T(root, duration or 0.18, props)
        stateTween:Play()
        return stateTween
    end

    local function setNormalState()
        windowStateChanging = true
        minimized = false
        fullscreen = false
        restoreChildrenVisibility()
        if setResizeEnabled then setResizeEnabled(true) end
        local tw = tweenRoot({Size = normalSize, Position = normalPos}, 0.20)
        tw.Completed:Connect(function()
            windowStateChanging = false
            persistNormalWindowState()
        end)
    end

    local function setMinimizedState()
        windowStateChanging = true
        fullscreen = false
        minimized = true
        if setResizeEnabled then setResizeEnabled(false) end
        cacheAndHideChildren()
        local target = UDim2.new(normalSize.X.Scale, normalSize.X.Offset, 0, header.Size.Y.Offset)
        local tw = tweenRoot({Size = target, Position = normalPos}, 0.18)
        tw.Completed:Connect(function()
            windowStateChanging = false
        end)
    end

    local function setFullscreenState()
        windowStateChanging = true
        minimized = false
        fullscreen = true
        restoreChildrenVisibility()
        if setResizeEnabled then setResizeEnabled(false) end
        local tw = tweenRoot({Size = UDim2.new(1, -20, 1, -20), Position = UDim2.fromScale(0.5, 0.5)}, 0.22)
        tw.Completed:Connect(function()
            windowStateChanging = false
        end)
    end
    
    local allGrips = {}
    local resizing = false
    local setResizeEnabled
    
    setResizeEnabled = function(enabled)
        for _, grip in pairs(allGrips) do
            grip.Active = enabled
            grip.Visible = enabled
        end
        if not enabled then
            resizing = false
        end
    end
    
    minBtn.MouseButton1Click:Connect(function()
        if windowStateChanging then return end
        
        if not minimized and not fullscreen then
            normalSize, normalPos = root.Size, root.Position
        end
        if minimized then
            setNormalState()
        else
            setMinimizedState()
        end
    end)
    fsBtn.MouseButton1Click:Connect(function()
        if windowStateChanging then return end
        
        if not minimized and not fullscreen then
            normalSize, normalPos = root.Size, root.Position
        end
        if fullscreen then
            setNormalState()
        else
            setFullscreenState()
        end
    end)
    local body = Create("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, -12, 1, -(46 + 12)), Position = UDim2.fromOffset(6, 46 + 6), ZIndex = z, Parent = root})
    local sidebar = Create("ScrollingFrame", {Name = "Sidebar", BackgroundColor3 = Theme.Panel, BorderSizePixel = 0, Size = UDim2.new(0, Window._sidebarWidth, 1, 0), ScrollBarThickness = 0, ScrollBarImageColor3 = Color3.fromRGB(0,0,0), ScrollBarImageTransparency = 1, CanvasSize = UDim2.fromOffset(0,0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, ZIndex = z + 1, Parent = body}, {Create("UICorner", {CornerRadius = UDim.new(0, 4)}), Create("UIStroke", {Color = Theme.Stroke, Thickness = 1, Transparency = 0.3}), Create("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}), Create("UIPadding", {PaddingTop = UDim.new(0, 6), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6)})})
    self:_createActiveUsersFooter(Window,body,sidebar,z)
    local content = Create("Frame", {Name = "Content", BackgroundColor3 = Theme.Panel, BorderSizePixel = 0, ClipsDescendants = true, Size = UDim2.new(1, -(Window._sidebarWidth + 6), 1, 0), Position = UDim2.new(0, Window._sidebarWidth + 6, 0, 0), ZIndex = z, Parent = body}, {Create("UICorner", {CornerRadius = UDim.new(0, 4)}), Create("UIStroke", {Color = Theme.Stroke, Thickness = 1, Transparency = 0.3})})
    function Window:_syncChatSurface()
        local chat=Window._selectedCategory and Window._selectedCategory._isGlobalChat
        local id=tostring(Library._bgImageId or "")
        content:SetAttribute("DendriteNoBgImage",chat==true)
        content.BackgroundTransparency=(chat or Library._bgImageEnabled and id~="" and id~="0") and 1 or 0
        local outline=content:FindFirstChildOfClass("UIStroke")
        if outline then outline.Enabled=true end
    end
    content:GetPropertyChangedSignal("BackgroundTransparency"):Connect(function()
        if Window._selectedCategory and Window._selectedCategory._isGlobalChat and content.BackgroundTransparency~=1 then content.BackgroundTransparency=1 end
    end)

    do
        
    local dragging = false
    local dragStart
    local frameStart
        local lastInput
    local RS = SRV("RunService")
        function update()
            if not dragging or not lastInput then return end
            local curPos = (lastInput.UserInputType == Enum.UserInputType.Touch) and lastInput.Position or UserInputService:GetMouseLocation()
            local delta = curPos - dragStart
            root.Position = UDim2.new(frameStart.X.Scale, frameStart.X.Offset + delta.X, frameStart.Y.Scale, frameStart.Y.Offset + delta.Y)
        end
        self:_connect(header.InputBegan, function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            if windowStateChanging or fullscreen then return end
                dragging = true
                lastInput = input
                dragStart = (input.UserInputType == Enum.UserInputType.Touch) and input.Position or UserInputService:GetMouseLocation()
                frameStart = root.Position
                self:_connect(input.Changed, function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragging = false
                        pcall(function()
                            if Library and root then
                                Library._libraryPosition = root.Position
                                Library._librarySize = root.Size
                            end
                        end)
                    end
                end)
            end
        end)
        self:_connect(header.InputChanged, function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                lastInput = input
            end
        end)
        self:_connect(UserInputService.InputChanged, function(input)
            if not dragging then return end
            if input == lastInput then
                update()
            end
        end)
        self:_connect(RS.RenderStepped, update)
        local resizingCount = 0
        
        
        local originalSetResizeEnabled = setResizeEnabled
        setResizeEnabled = function(enabled)
            originalSetResizeEnabled(enabled)
            if not enabled then
                
                resizingCount = 0
                
                T(rootStroke, 0.15, {Thickness = 1, Transparency = 0.3}):Play()
            end
        end
        local function resizeStartEffect()
            T(rootStroke, 0.15, {Thickness = 2, Transparency = 0.15}):Play()
        end
        local function resizeEndEffect()
            local tw = T(rootStroke, 0.18, {Thickness = 3, Transparency = 0.05})
            tw:Play()
            tw.Completed:Connect(function()
                T(rootStroke, 0.25, {Thickness = 1, Transparency = 0.3}):Play()
            end)
        end
        local function addCornerGrip(mode, showVisual)
            local gp = {tl = Vector2.new(0,0), tr = Vector2.new(1,0), bl = Vector2.new(0,1), br = Vector2.new(1,1)}
            local ap = gp[mode] or gp.br
            local grip = Create("Frame", {Name = "Grip_"..mode, BackgroundTransparency = 1, Size = UDim2.fromOffset(26,26), Position = UDim2.new(ap.X, ap.X==1 and 0 or 0, ap.Y, ap.Y==1 and 0 or 0), AnchorPoint = ap, ZIndex = z + 3, Parent = root})
            table.insert(allGrips, grip) 
            if showVisual then
                                local gripRoot = Create("Frame", {BackgroundTransparency = 1, Size = UDim2.fromOffset(16,16), AnchorPoint = Vector2.new(1,1), Position = UDim2.new(1,-4,1,-4), ZIndex = z + 4, Parent = grip})
                
                local gripElements = {}
                local dotSize = 2
                local spacing = 4
                
                local dotPositions = {
                    {x = 12, y = 12},
                    {x = 8, y = 12},
                    {x = 12, y = 8},
                    {x = 4, y = 12},
                    {x = 8, y = 8}, 
                    {x = 12, y = 4}
                }
                
                for i, pos in ipairs(dotPositions) do
                    local dot = Create("Frame", {
                        BackgroundColor3 = Theme.Accent,
                        BackgroundTransparency = 0.4,
                        BorderSizePixel = 0,
                        Size = UDim2.fromOffset(dotSize, dotSize),
                        Position = UDim2.fromOffset(pos.x, pos.y),
                        ZIndex = z + 5 + i,
                        Parent = gripRoot
                    }, {
                        Create("UICorner", {CornerRadius = UDim.new(0, 1)}) 
                    })
                    
                    gripElements[#gripElements + 1] = {dot = dot, originalPos = pos}
                end
                
                
                local function hover(on)
                    for i, entry in ipairs(gripElements) do
                        local dot = entry.dot
                        
                        if on then
                            
                            T(dot, 0.15, {
                                BackgroundTransparency = 0.1,
                                Size = UDim2.fromOffset(dotSize + 1, dotSize + 1)
                            }):Play()
                        else
                            
                            T(dot, 0.2, {
                                BackgroundTransparency = 0.4,
                                Size = UDim2.fromOffset(dotSize, dotSize)
                            }):Play()
                        end
                    end
                end
                
                grip.MouseEnter:Connect(function() hover(true) end)
                grip.MouseLeave:Connect(function() hover(false) end)
            end
            local resizing = false
            local startMouse, startAbsPos, startAbsSize, parentAbs
            local minW, minH = 520, 380
            grip.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    if windowStateChanging or minimized or fullscreen then return end 
                    resizing = true
                    resizingCount = resizingCount + 1
                    if resizingCount == 1 then resizeStartEffect() end
                    local pos = (input.UserInputType == Enum.UserInputType.Touch) and input.Position or UserInputService:GetMouseLocation()
                    startMouse = Vector2.new(pos.X, pos.Y)
                    startAbsPos = root.AbsolutePosition
                    startAbsSize = root.AbsoluteSize
                    parentAbs = root.Parent.AbsolutePosition
                    input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then resizing = false end end)
                end
            end)
            self:_connect(UserInputService.InputChanged, function(input)
                if not resizing then return end
                if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
                local pos = (input.UserInputType == Enum.UserInputType.Touch) and input.Position or UserInputService:GetMouseLocation()
                local dx = pos.X - startMouse.X
                local dy = pos.Y - startMouse.Y
                local left, top = startAbsPos.X, startAbsPos.Y
                local right, bottom = startAbsPos.X + startAbsSize.X, startAbsPos.Y + startAbsSize.Y
                if mode == "br" then right = right + dx bottom = bottom + dy end
                if mode == "bl" then left = left + dx bottom = bottom + dy end
                if mode == "tr" then right = right + dx top = top + dy end
                if mode == "tl" then left = left + dx top = top + dy end
                local newW = math.max(minW, right - left)
                local newH = math.max(minH, bottom - top)
                
                if mode == "bl" then left = right - newW end
                if mode == "tr" then top = bottom - newH end
                if mode == "tl" then left = right - newW top = bottom - newH end
                local centerX = left + newW/2
                local centerY = top + newH/2
                root.Size = UDim2.fromOffset(newW, newH)
                root.Position = UDim2.fromOffset(centerX - parentAbs.X, centerY - parentAbs.Y)
            end)
            grip.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    if resizing then
                        resizing = false
                        resizingCount = math.max(0, resizingCount - 1)
                        if resizingCount == 0 then
                            resizeEndEffect()
                            pcall(function()
                                if Library and root then
                                    Library._librarySize = root.Size
                                    Library._libraryPosition = root.Position
                                end
                            end)
                        end
                    end
                end
            end)
        end
        addCornerGrip("br", true)
        addCornerGrip("bl", false)
        addCornerGrip("tr", false)
        addCornerGrip("tl", false)
    end
    function Window:AddCategory(o)
        o = o or {}
        local name = tostring(o.Name or "Category")
        local icon = o.Icon
        local Category = { Name = name, _pages = {}, _selectedPage = nil, _isGlobalChat = o._GlobalChat == true }
        local btn = Create("TextButton", {BackgroundTransparency = 1, AutoButtonColor = false, Text = "", Size = UDim2.new(1, 0, 0, 38), ZIndex = z + 2, Parent = sidebar})
        if Category._isGlobalChat then btn.LayoutOrder=2147483647 end
        local inner = Create("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, -2, 1, -2), Position = UDim2.fromOffset(1,1), Parent = btn})
        local iconImg
        if icon then
            if type(icon) == "number" or tostring(icon):match("^%d+$") then icon = "rbxassetid://" .. tostring(icon) end
            iconImg = Create("ImageLabel", {BackgroundTransparency = 1, Size = UDim2.fromOffset(16,16), Position = UDim2.fromOffset(4, 11), Image = icon, ImageColor3 = Theme.SubText, ZIndex = z + 3, Parent = inner})
            Library:ApplyIcon(iconImg,icon)
        end
        local lbl = Create("TextLabel", {BackgroundTransparency = 1, Size = UDim2.new(1, -32, 1, 0), Position = UDim2.fromOffset( (icon and 24) or 24, 0), Text = name, Font = Fonts.Medium, TextSize = 14, TextColor3 = Theme.SubText, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = z + 3, Parent = inner})
        do
            local ts = SRV("TextService")
            local function fitCategoryLabel()
                local leftPad = 24
                local avail = (inner.AbsoluteSize.X or 100) - leftPad - 8
                if not avail or avail <= 0 then return end
                local size = 14
                local minimum=12
                while size >= minimum do
                    local tb = ts:GetTextSize(name or "", size, Fonts.Medium, Vector2.new(1000, 38))
                    if tb.X <= avail then break end
                    size = size - 1
                end
                lbl.TextSize = math.max(minimum,size)
            end
            task.defer(fitCategoryLabel)
            btn:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitCategoryLabel)
        end
        local catInd = Create("Frame", {BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Size = UDim2.new(0,0,0,2), AnchorPoint = Vector2.new(0,1), Position = UDim2.new(0,0,1,0), Visible = false, ZIndex = z + 3, Parent = inner})
        btn.MouseEnter:Connect(function() if Window._selectedCategory ~= Category then T(lbl, 0.12, {TextColor3 = Theme.Text}):Play() if iconImg then T(iconImg, 0.12, {ImageColor3 = Theme.Text}):Play() end end end)
        btn.MouseLeave:Connect(function() if Window._selectedCategory ~= Category then T(lbl, 0.12, {TextColor3 = Theme.SubText}):Play() if iconImg then T(iconImg, 0.12, {ImageColor3 = Theme.SubText}):Play() end end end)
        local catContainer = Create("Frame", {BackgroundTransparency = 1, Size = UDim2.fromScale(1,1), Visible = false, Parent = content})
    local subBar = Create("ScrollingFrame", {BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, -10, 0, 24), Position = UDim2.fromOffset(5, 5), ScrollBarThickness = 0, ScrollBarImageTransparency = 1, CanvasSize = UDim2.fromOffset(0,0), AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollingDirection = Enum.ScrollingDirection.X, ZIndex = z + 1, Parent = catContainer}, {Create("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), VerticalAlignment = Enum.VerticalAlignment.Center, HorizontalAlignment = Enum.HorizontalAlignment.Left})})
    
    if not Window._globalSearchCreated then
        Window._globalSearchCreated = true
    Window._globalSearchPopup = Create("Frame", {BackgroundColor3 = Theme.Bg, BorderSizePixel = 0, Visible = false, Size = UDim2.fromOffset(210, 30), Position = UDim2.fromOffset(0,0), AnchorPoint = Vector2.new(0,0), ZIndex = z + 500, Parent = root}, {
            Create("UICorner", {CornerRadius = UDim.new(0,6)}),
            Create("UIStroke", {Name = "Stroke", Color = Theme.Stroke, Thickness = 1, Transparency = 0.4}),
            Create("UIPadding", {PaddingLeft = UDim.new(0,8), PaddingRight = UDim.new(0,8), PaddingTop = UDim.new(0,4), PaddingBottom = UDim.new(0,4)})
        })
        Window._globalSearchBox = Create("TextBox", {BackgroundTransparency = 1, ClearTextOnFocus = false, Text = "", PlaceholderText = "Search...", PlaceholderColor3 = Theme.SubText, TextColor3 = Theme.Text, Font = Fonts.Medium, TextSize = 13, Size = UDim2.new(1,0,1,0), TextXAlignment = Enum.TextXAlignment.Left, Parent = Window._globalSearchPopup})
        
        
        Window._filteredPage = nil
        Window._activeHighlightStroke = nil
        Window._activeStrokeOrigColor = nil
        Window._activeStrokeOrigThickness = nil
        Window._activeStrokeOrigTrans = nil
        
        function Window:RestoreColumns()
            if self._filteredPage and self._filteredPage._columnsFrames then
                for _, cfr in ipairs(self._filteredPage._columnsFrames) do cfr.Visible = true end
            end
            self._filteredPage = nil
            if self._activeHighlightStroke and self._activeHighlightStroke.Parent then
                self._activeHighlightStroke.Color = self._activeStrokeOrigColor or self._activeHighlightStroke.Color
                self._activeHighlightStroke.Thickness = self._activeStrokeOrigThickness or 1
                self._activeHighlightStroke.Transparency = self._activeStrokeOrigTrans or self._activeHighlightStroke.Transparency
            end
            self._activeHighlightStroke = nil
        end
        
        function Window:ToggleSearch(show)
            
            if windowStateChanging then return end
            
            show = (show == nil) and (not self._globalSearchPopup.Visible) or show
            if show then
                
                if self._searchForceClosedUntil and os.clock() < (self._searchForceClosedUntil or 0) then
                    if self._currentSearchBtn and self._searchForceClosedSource and self._currentSearchBtn == self._searchForceClosedSource then
                        return
                    end
                end
                
                if self._globalSearchPopup.Visible and self._searchOwner and self._searchOwner == self._currentSearchBtn then
                    if self._currentSearchBtn and self._currentSearchBtn.Parent then
                        local btnAbs = self._currentSearchBtn.AbsolutePosition
                        local rootAbs = root.AbsolutePosition
                        local btnSize = self._currentSearchBtn.AbsoluteSize
                        local popupW = 210
                        local px = btnAbs.X - rootAbs.X
                        local maxX = root.AbsoluteSize.X - popupW - 4
                        if px < 4 then px = 4 elseif px > maxX then px = maxX end
                        local py = btnAbs.Y - rootAbs.Y + btnSize.Y + 6
                        self._globalSearchPopup.Position = UDim2.fromOffset(px, py)
                    end
                    return
                end
                self._globalSearchPopup.Visible = true
        
        self._searchOwner = self._currentSearchBtn
                
                self._searchForceClosedUntil = nil
                self._searchForceClosedSource = nil
                
                if Window._currentSearchBtn then
                    local btnAbs = Window._currentSearchBtn.AbsolutePosition
                    local rootAbs = root.AbsolutePosition
                    local btnSize = Window._currentSearchBtn.AbsoluteSize
                    local popupW = 210
                    
                    local px = btnAbs.X - rootAbs.X
                    local maxX = root.AbsoluteSize.X - popupW - 4
                    if px < 4 then px = 4 elseif px > maxX then px = maxX end
                    local py = btnAbs.Y - rootAbs.Y + btnSize.Y + 6
                    self._globalSearchPopup.Position = UDim2.fromOffset(px, py)
                end
                
                
                local stroke = self._globalSearchPopup:FindFirstChild("Stroke")
                if stroke then stroke.Thickness = 2.2 stroke.Transparency = 0.75 end
                self._globalSearchPopup.BackgroundTransparency = 1
                self._globalSearchPopup.Size = UDim2.fromOffset(0,0)
                T(self._globalSearchPopup,0.22,{Size = UDim2.fromOffset(210,30)}):Play()
                T(self._globalSearchPopup,0.25,{BackgroundTransparency = 0}):Play()
                if stroke then T(stroke,0.35,{Thickness = 1, Transparency = 0.4}):Play() end
                task.defer(function() pcall(function() self._globalSearchBox:CaptureFocus() end) end)
            else
                self._globalSearchPopup.Visible = false
                self._globalSearchBox.Text = ""
                self:RestoreColumns()
                self._searchOwner = nil
                
                self._searchForceClosedUntil = os.clock() + 0.25
                self._searchForceClosedSource = self._currentSearchBtn or self._searchOwner
            end
        end
        
        function Window:ApplySearchFilter()
            local term = self._globalSearchBox.Text or ""
            if term == "" then
                self:RestoreColumns()
                return
            end
            local match = self:Search(term, true)
            if match and match.page and match.groupFrame then
                local wasSearchOpen = self._globalSearchPopup.Visible
                
                
                if self._selectedCategory ~= match.category then
                    match.category:Select()
                end
                if match.category._selectedPage ~= match.page then
                    match.page:Select()
                end
                
                
                if wasSearchOpen then
                    self._globalSearchPopup.Visible = true
                    
                    self._currentSearchBtn = match.category and match.category._searchBtn or self._currentSearchBtn
                    
                    if self._currentSearchBtn and self._currentSearchBtn.Parent then
                        
                        self._searchOwner = self._currentSearchBtn
                        local btnAbs = self._currentSearchBtn.AbsolutePosition
                        local rootAbs = root.AbsolutePosition
                        local btnSize = self._currentSearchBtn.AbsoluteSize
                        local popupW = 210
                        
                        local px = btnAbs.X - rootAbs.X
                        local maxX = root.AbsoluteSize.X - popupW - 4
                        if px < 4 then px = 4 elseif px > maxX then px = maxX end
                        local py = btnAbs.Y - rootAbs.Y + btnSize.Y + 6
                        self._globalSearchPopup.Position = UDim2.fromOffset(px, py)
                    end
                end
                
                
                local page = match.page
                if page._columnsFrames then
                    self._filteredPage = page
                    for _, cfr in ipairs(page._columnsFrames) do
                        cfr.Visible = (cfr == match.groupFrame.Parent)
                    end
                end
                
                
                local stroke = nil
                for _, child in ipairs(match.groupFrame:GetChildren()) do
                    if child:IsA("UIStroke") then stroke = child break end
                end
                if stroke then
                    if self._activeHighlightStroke ~= stroke then
                        if self._activeHighlightStroke and self._activeHighlightStroke.Parent then
                            self._activeHighlightStroke.Color = self._activeStrokeOrigColor or self._activeHighlightStroke.Color
                            self._activeHighlightStroke.Thickness = self._activeStrokeOrigThickness or 1
                            self._activeHighlightStroke.Transparency = self._activeStrokeOrigTrans or self._activeHighlightStroke.Transparency
                        end
                        self._activeHighlightStroke = stroke
                        self._activeStrokeOrigColor = stroke.Color
                        self._activeStrokeOrigThickness = stroke.Thickness
                        self._activeStrokeOrigTrans = stroke.Transparency
                    end
                    stroke.Color = Theme.Accent
                    stroke.Transparency = 0.15
                    T(stroke,0.35,{Thickness = 2}):Play()
                end
            end
        end
        
        
        local lastChange = 0
        Window._globalSearchBox:GetPropertyChangedSignal("Text"):Connect(function()
            if not Window._globalSearchPopup.Visible then return end
            if Window._globalSearchBox.Text == "" then Window:RestoreColumns() return end
            lastChange = lastChange + 1
            local version = lastChange
            task.delay(0.15, function() if version == lastChange then Window:ApplySearchFilter() end end)
        end)
        
        Window._globalSearchBox.FocusLost:Connect(function(enter)
            if enter then Window:ApplySearchFilter() end
        end)
        
        Window._globalSearchBox.ReturnPressedFromOnScreenKeyboard:Connect(function() Window:ApplySearchFilter() end)
        
        Library:_connect(UserInputService.InputBegan, function(inp)
            if Window._globalSearchPopup.Visible and (inp.KeyCode == Enum.KeyCode.Escape) then Window:ToggleSearch(false) end
        end)
        
        Library:_connect(UserInputService.InputBegan, function(inp)
            if not Window._globalSearchPopup.Visible then return end
            
            if windowStateChanging then return end
            if inp.UserInputType == Enum.UserInputType.MouseButton1 then
                local pos = UserInputService:GetMouseLocation()

                
                local searchAbs = Window._globalSearchPopup.AbsolutePosition
                local searchSz = Window._globalSearchPopup.AbsoluteSize
                local insideSearch = pos.X >= searchAbs.X and pos.X <= searchAbs.X+searchSz.X and pos.Y >= searchAbs.Y and pos.Y <= searchAbs.Y+searchSz.Y

                
                local insideAnyBtn = false
                for _, cat in ipairs(Window._categories or {}) do
                    local b = cat._searchBtn
                    if b and b.Parent then
                        local bAbs = b.AbsolutePosition
                        local bSz = b.AbsoluteSize
                        if pos.X >= bAbs.X and pos.X <= bAbs.X+bSz.X and pos.Y >= bAbs.Y and pos.Y <= bAbs.Y+bSz.Y then
                            insideAnyBtn = true
                            break
                        end
                    end
                end

                
                if not insideSearch and not insideAnyBtn then
                    Window:ToggleSearch(false)
                end
            end
        end)
    end
    
    
    local searchBtn = Create("TextButton", {BackgroundColor3 = Theme.Button, AutoButtonColor = false, Size = UDim2.fromOffset(32,24), Text = "", Font = Fonts.Medium, TextSize = 14, TextColor3 = Theme.Text, ZIndex = z + 2, Parent = subBar}, {
        Create("UICorner", {CornerRadius = UDim.new(0,5)}),
        Create("UIStroke", {Color = Theme.Stroke, Thickness = 1, Transparency = 0.45})
    })
    searchBtn:SetAttribute("DendriteImageBackgroundTransparent",true)
    searchBtn:SetAttribute("DendriteOrigBgT",0)
    local backgroundId=tostring(Library._bgImageId or "")
    searchBtn.BackgroundTransparency=Library._bgImageEnabled and backgroundId~="" and backgroundId~="0" and 1 or 0
    local searchIcon = Create("ImageLabel", {Name="SearchIcon", BackgroundTransparency=1, Position=UDim2.fromOffset(6,2), Size=UDim2.fromOffset(20,20), ImageColor3=Theme.Text, ZIndex=z+3, Parent=searchBtn})
    Library:ApplyIcon(searchIcon,"text-search")
    Category._searchBtn = searchBtn
    
    searchBtn.MouseEnter:Connect(function() T(searchBtn,0.12,{BackgroundColor3 = Theme.Hover}):Play() end)
    searchBtn.MouseLeave:Connect(function() T(searchBtn,0.12,{BackgroundColor3 = Theme.Button}):Play() end)
    searchBtn.MouseButton1Click:Connect(function()
        
        if windowStateChanging then return end
        
        local isOpen = Window._globalSearchPopup and Window._globalSearchPopup.Visible
        local owner = Window._searchOwner
        if isOpen and owner == searchBtn then
            
            Window:ToggleSearch(false)
            return
        end
        if isOpen and owner ~= searchBtn then
            
            Window._currentSearchBtn = searchBtn
            Window:ToggleSearch(true)
            return
        end
        
        Window._currentSearchBtn = searchBtn
        Window:ToggleSearch(true)
    end)
    local pageArea = Create("Frame", {BackgroundTransparency = 1, ClipsDescendants = true, Size = UDim2.new(1, -10, 1, -(24 + 10 + 6)), Position = UDim2.fromOffset(5, 24 + 9), Parent = catContainer})
        function Category:Select()
            if Window._selectedCategory and Window._selectedCategory._label then
                T(Window._selectedCategory._label, 0.12, {TextColor3 = Theme.SubText}):Play()
                if Window._selectedCategory._indicator then Window._selectedCategory._indicator.Visible = false Window._selectedCategory._indicator.Size = UDim2.fromOffset(0,2) end
                if Window._selectedCategory._icon then T(Window._selectedCategory._icon, 0.12, {ImageColor3 = Theme.SubText}):Play() end
            end
            Window._selectedCategory = Category
            Window:_syncChatSurface()
            
            Window._currentSearchBtn = Category._searchBtn or Window._currentSearchBtn
            for _, f in ipairs(content:GetChildren()) do if f:IsA("Frame") then f.Visible = false end end
            catContainer.Visible = true
            T(lbl, 0.12, {TextColor3 = Theme.Text}):Play()
            if iconImg then T(iconImg, 0.12, {ImageColor3 = Theme.Text}):Play() end
            catInd.Visible = true
            
            T(catInd, 0.2, {Size = UDim2.new(1, -8, 0, 2), Position = UDim2.new(0,4,1,0)}):Play()
            if not Category._selectedPage and #Category._pages > 0 then Category._pages[1]:Select() end
        end
        btn.MouseButton1Click:Connect(function() Category:Select() end)
    function Category:AddSection(p)
            p = p or {}
            local pname = tostring(p.Name or "Page")
            local Page = { Name = pname, _blocks = {}, _columns = Clamp(tonumber(p.Columns) or 2, 1, 3) }
            local tb = TextService:GetTextSize(pname, 12, Fonts.Medium, Vector2.new(1000, 22))
            
            local maxWidth = math.min(tb.X + 16, 140)
            local subBtn = Create("TextButton", {BackgroundTransparency = 1, AutoButtonColor = false, Text = pname, TextColor3 = Theme.SubText, Font = Fonts.Medium, TextSize = 12, Size = UDim2.fromOffset(maxWidth, 22), TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = z + 2, Parent = subBar})
            local subInd = Create("Frame", {BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Size = UDim2.new(0,0,0,2), AnchorPoint = Vector2.new(0,1), Position = UDim2.new(0,4,1,0), Visible = false, ZIndex = z + 3, Parent = subBtn})
            subBtn.MouseEnter:Connect(function() if Category._selectedPage ~= Page then T(subBtn, 0.12, {TextColor3 = Theme.Text}):Play() end end)
            subBtn.MouseLeave:Connect(function() if Category._selectedPage ~= Page then T(subBtn, 0.12, {TextColor3 = Theme.SubText}):Play() end end)
            local pageFrame = Create("Frame", {BackgroundTransparency = 1, Size = UDim2.fromScale(1,1), Visible = false, Parent = pageArea})
            Page._frame, Page._tabButton, Page._category = pageFrame, subBtn, Category
            local cols = {}
            do
            local pad = 4
                local cw = 1 / Page._columns
                for i=1, Page._columns do
                local col = Create("ScrollingFrame", {BackgroundTransparency = 1, ClipsDescendants = true, Size = UDim2.new(cw, -(pad * (Page._columns + 1)) / Page._columns, 1, -2), Position = UDim2.new((i-1)*cw, pad * i - (pad / Page._columns), 0, 1), ScrollBarThickness = 2, ScrollBarImageColor3 = Theme.Scrollbar, ScrollBarImageTransparency = 0.2, BorderSizePixel = 0, CanvasSize = UDim2.fromOffset(0,0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, Parent = pageFrame}, {Create("UIListLayout", {Padding = UDim.new(0, 3), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder}), Create("UIPadding", {PaddingLeft = UDim.new(0,2), PaddingRight = UDim.new(0,2), PaddingTop = UDim.new(0,2), PaddingBottom = UDim.new(0,3)})})
                    cols[i] = col
                end
            end
            Page._columnsFrames = cols
            function Page:Select()
                for _, pfr in ipairs(pageArea:GetChildren()) do if pfr:IsA("Frame") then pfr.Visible = false end end
                pageFrame.Visible = true
                Category._selectedPage = Page
                for _, b in ipairs(subBar:GetChildren()) do
                    if b:IsA("TextButton") then
                        T(b, 0.12, {TextColor3 = Theme.SubText}):Play()
                        local u = b:FindFirstChildOfClass("Frame") if u then u.Visible = false u.Size = UDim2.fromOffset(0,2) end
                    end
                end
                T(subBtn, 0.12, {TextColor3 = Theme.Text}):Play()
                subInd.Visible = true
                T(subInd, 0.2, {Size = UDim2.new(1, -8, 0, 2), Position = UDim2.new(0,4,1,0)}):Play()
            end
            subBtn.MouseButton1Click:Connect(function() Page:Select() end)
            
            Category.AddPage = Category.AddSection
            function Page:AddPage(g)
                g = g or {}
                local gName = tostring(g.Name or "Block")
                local desc = g.Description
                local side = Clamp(tonumber(g.Side) or 1, 1, Page._columns)
                local Group = { Name = gName, _controls = {} }
                local gFrame = Create("Frame", {BackgroundColor3 = Theme.Bg, ClipsDescendants = true, Size = UDim2.new(1, -4, 0, 58), AutomaticSize = Enum.AutomaticSize.Y, BorderSizePixel = 0, ZIndex = z + 1, Parent = cols[side]}, {
                    Create("UICorner", {CornerRadius = UDim.new(0, 4)}),
                    Create("UIStroke", {Color = Theme.Stroke, Thickness = 1, Transparency = 0.3}),
                    Create("UIPadding", {PaddingLeft = UDim.new(0,6), PaddingRight = UDim.new(0,6), PaddingTop = UDim.new(0,6), PaddingBottom = UDim.new(0,6)})
                })
                Window._mascotTargets[#Window._mascotTargets+1]={Frame=gFrame,Kind="section",Key=Category.Name.."/"..Page.Name.."/"..gName.."/"..tostring(side)}
                Create("TextLabel", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18), Text = gName, Font = Fonts.Bold, TextSize = 14, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = z + 2, Parent = gFrame})

                if g.AutoRotateToggle == true then
                    local arVal = false
                    local arSignal = Signal()

                    local autoWrap = Create("Frame", {BackgroundTransparency = 1, Size = UDim2.fromOffset(130, 18), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -2, 0, 0), ZIndex = z + 3, Parent = gFrame})
                    Create("TextLabel", {BackgroundTransparency = 1, Size = UDim2.new(1, -42, 1, 0), Position = UDim2.fromOffset(0, 0), Text = "Auto Rotate", Font = Fonts.Medium, TextSize = 11, TextColor3 = Theme.SubText, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = z + 3, Parent = autoWrap})

                    local shell = Create("Frame", {BackgroundColor3 = Color3.fromRGB(50,50,50), Size = UDim2.fromOffset(32, 14), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), ZIndex = z + 3, Parent = autoWrap})
                    local shellCorner = Create("UICorner", {CornerRadius = UDim.new(0, 4), Parent = shell})
                    local recess = Create("Frame", {BackgroundColor3 = Theme.Bg, Size = UDim2.fromOffset(28, 10), Position = UDim2.fromOffset(2, 2), Parent = shell})
                    local recessCorner = Create("UICorner", {CornerRadius = UDim.new(0, 4), Parent = recess})
                    pcall(function() shell:SetAttribute("DendriteNoBgImage", true) end)
                    pcall(function() recess:SetAttribute("DendriteNoBgImage", true) end)

                    local accentFill = Create("Frame", {BackgroundColor3 = Theme.Accent, BackgroundTransparency = 1, Size = UDim2.fromScale(1,1), Parent = shell})
                    local accentCorner = Create("UICorner", {CornerRadius = UDim.new(0, 4), Parent = accentFill})
                    pcall(function() accentFill:SetAttribute("DendriteNoBgImage", true) end)
                    local knob = Create("Frame", {BackgroundColor3 = Theme.Scrollbar, Size = UDim2.fromOffset(8,8), Position = UDim2.new(0,3,0.5,0), AnchorPoint = Vector2.new(0,0.5), Parent = shell})
                    local knobCorner = Create("UICorner", {CornerRadius = UDim.new(1,0), Parent = knob})
                    local shellStroke = Create("UIStroke", {Color = Theme.Stroke, Thickness = 1, Transparency = 0.45, Parent = shell})
                    local shellHighlight = Create("Frame", {BackgroundColor3 = Color3.fromRGB(255,255,255), BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, -6, 0, 1), Position = UDim2.fromOffset(3, 2), Parent = shell})
                    local highlightCorner = Create("UICorner", {CornerRadius = UDim.new(0, 4), Parent = shellHighlight})

                    local function autoToggleMetrics()
                        if Library and Library.GetRoundToggles and Library:GetRoundToggles() then
                            return { corner = UDim.new(1, 0), knobSize = UDim2.fromOffset(10, 10), offX = 3, onX = -13 }
                        end
                        return { corner = UDim.new(0, 4), knobSize = UDim2.fromOffset(8, 8), offX = 3, onX = -11 }
                    end

                    local function isRoundToggleStyle()
                        return Library and Library.GetRoundToggles and Library:GetRoundToggles()
                    end

                    local function autoTogglePalette(isOn)
                        if isOn then
                            return Color3.fromRGB(50,50,50), Theme.Bg, Theme.Accent, Theme.Text, Theme.Stroke, 1, 0
                        end
                        return isRoundToggleStyle() and Theme.Bg or Color3.fromRGB(50,50,50), Theme.Bg, Theme.Accent, Theme.Scrollbar, Theme.Stroke, 1, 1
                    end

                    local function applyAutoToggleStyle(immediate)
                        local m = autoToggleMetrics()
                        shellCorner.CornerRadius = m.corner
                        recessCorner.CornerRadius = m.corner
                        accentCorner.CornerRadius = m.corner
                        highlightCorner.CornerRadius = m.corner
                        knobCorner.CornerRadius = UDim.new(1,0)
                        local targetPos = arVal and UDim2.new(1, m.onX, 0.5, 0) or UDim2.new(0, m.offX, 0.5, 0)
                        local track, recessColor, accentColor, knobColor, strokeColor, highlightT, accentT = autoTogglePalette(arVal)
                        local recessT = isRoundToggleStyle() and 1 or 0
                        if immediate then
                            knob.Size = m.knobSize
                            knob.Position = targetPos
                            shell.BackgroundColor3 = track
                            recess.BackgroundColor3 = recessColor
                            recess.BackgroundTransparency = recessT
                            accentFill.BackgroundColor3 = accentColor
                            accentFill.BackgroundTransparency = accentT
                            knob.BackgroundColor3 = knobColor
                            shellStroke.Color = strokeColor
                            shellHighlight.BackgroundTransparency = highlightT
                        else
                            T(knob, 0.16, {Size = m.knobSize, Position = targetPos, BackgroundColor3 = knobColor}):Play()
                            T(shell, 0.16, {BackgroundColor3 = track}):Play()
                            T(recess, 0.16, {BackgroundColor3 = recessColor, BackgroundTransparency = recessT}):Play()
                            T(accentFill, 0.22, {BackgroundColor3 = accentColor, BackgroundTransparency = accentT}):Play()
                            T(shellStroke, 0.2, {Color = strokeColor}):Play()
                            T(shellHighlight, 0.18, {BackgroundTransparency = highlightT}):Play()
                        end
                    end

                    local button = Create("TextButton", {BackgroundTransparency = 1, AutoButtonColor = false, Size = UDim2.new(1, 0, 1, 0), Text = "", ZIndex = z + 4, Parent = autoWrap})
                    pcall(function() button:SetAttribute("DendriteNoTranslate", true) end)

                    local function setAuto(v, silent)
                        arVal = (v == true)
                        applyAutoToggleStyle(false)
                        if not silent then arSignal:Fire(arVal) end
                    end

                    button.MouseButton1Click:Connect(function()
                        setAuto(not arVal)
                    end)
                    if Library and Library._registerToggleStyleListener then
                        Library:_registerToggleStyleListener(function(_, immediate)
                            applyAutoToggleStyle(immediate)
                        end)
                    else
                        applyAutoToggleStyle(true)
                    end
                    setAuto(false, true)

                    Group._autoRotateToggle = {}
                    function Group._autoRotateToggle:Set(v, silent)
                        setAuto(v, silent)
                    end
                    function Group._autoRotateToggle:Get()
                        return arVal
                    end
                    function Group._autoRotateToggle:OnChanged(fn)
                        return arSignal:Connect(fn)
                    end
                end
                local y = 22
                if desc and #desc > 0 then
                    
                    local infoBtn = Create("TextButton", {BackgroundTransparency = 1, Size = UDim2.fromOffset(18,18), Position = UDim2.new(1, -6, 0, 1), AnchorPoint = Vector2.new(1,0), Text = "i", TextColor3 = Theme.SubText, Font = Fonts.Bold, TextSize = 14, AutoButtonColor = false, ZIndex = z + 6, Parent = gFrame})
                    pcall(function() infoBtn:SetAttribute("DendriteNoTranslate", true) end)
                    
                    local hoverCircle = Create("Frame", {BackgroundColor3 = Color3.fromRGB(40,42,41), BackgroundTransparency = 1, Size = infoBtn.Size, Position = infoBtn.Position, AnchorPoint = Vector2.new(1,0), ZIndex = z + 5, Parent = gFrame})
                    Create("UICorner", {CornerRadius = UDim.new(1,0), Parent = hoverCircle})
                    Create("UICorner", {CornerRadius = UDim.new(1,0), Parent = infoBtn})
                    local iStroke = Create("UIStroke", {Color = Theme.Stroke, Thickness = 1.8, Transparency = 0, Parent = hoverCircle})
                    
                    local function hover(on)
                        if on then
                            T(hoverCircle,0.16,{BackgroundTransparency = 0.15}):Play()
                            T(infoBtn,0.14,{TextColor3 = Theme.Text}):Play()
                            T(iStroke,0.18,{Color = Theme.Text}):Play()
                        else
                            if popup and popup.Visible then return end
                            T(hoverCircle,0.20,{BackgroundTransparency = 1}):Play()
                            T(infoBtn,0.18,{TextColor3 = Theme.SubText}):Play()
                            T(iStroke,0.22,{Color = Theme.Stroke}):Play()
                        end
                    end
                    infoBtn.MouseEnter:Connect(function() hover(true) end)
                    infoBtn.MouseLeave:Connect(function() hover(false) end)
                    
                    
                    local meas = TextService:GetTextSize(desc, 12, Fonts.Regular, Vector2.new(320, math.huge))
                    local baseW = math.clamp(meas.X + 30, 140, 340)
                    local popup = Create("Frame", {BackgroundColor3 = Color3.fromRGB(28,30,29), BorderSizePixel = 0, Visible = false, Size = UDim2.new(0, baseW, 0, 0), ZIndex = z + 500, Parent = gFrame}, {
                        Create("UICorner", {CornerRadius = UDim.new(0,100)}),
                        Create("UIStroke", {Color = Theme.Stroke, Thickness = 1, Transparency = 0.4}),
                        Create("UIPadding", {PaddingLeft = UDim.new(0,10), PaddingRight = UDim.new(0,10), PaddingTop = UDim.new(0,6), PaddingBottom = UDim.new(0,6)})
                    })
                    local pText = Create("TextLabel", {BackgroundTransparency = 1, Size = UDim2.new(1,0,0,0), TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Text = desc, Font = Fonts.Regular, TextSize = 12, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = z + 501, Parent = popup})
                    pText.AutomaticSize = Enum.AutomaticSize.Y
                    popup.AutomaticSize = Enum.AutomaticSize.Y
                    popup.ClipsDescendants = true
                    
                    
                    
                    local function positionPopup()
                        local relX = infoBtn.AbsolutePosition.X - gFrame.AbsolutePosition.X
                        local desired = relX - popup.AbsoluteSize.X/2 + infoBtn.AbsoluteSize.X/2
                        desired = math.clamp(desired, 4, math.max(4, gFrame.AbsoluteSize.X - popup.AbsoluteSize.X - 4))
                        popup.Position = UDim2.fromOffset(desired, 20)
                    end
                    local showing = false
                    local function show()
                        if showing then return end
                        showing = true
                        popup.Visible = true
                        popup.Size = UDim2.new(0, baseW, 0, 0)
                        positionPopup()
                        T(popup,0.18,{Size = UDim2.new(0,baseW,0,pText.AbsoluteSize.Y + 12)}):Play()
                        T(infoBtn,0.15,{BackgroundColor3 = Color3.fromRGB(48,52,50)}):Play()
                        T(iStroke,0.15,{Transparency = 0.35}):Play()
                    end
                    local function hide()
                        if not showing then return end
                        showing = false
                        local tw = T(popup,0.15,{Size = UDim2.new(0,baseW,0,0)})
                        tw:Play()
                        tw.Completed:Connect(function()
                            if not showing then
                                popup.Visible = false
                                T(infoBtn,0.18,{BackgroundColor3 = Color3.fromRGB(36,38,37)}):Play()
                                T(iStroke,0.18,{Transparency = 0.55}):Play()
                            end
                        end)
                    end
                    infoBtn.MouseEnter:Connect(show)
                    infoBtn.MouseLeave:Connect(function()
                        
                        local con; con = Library:_connect(SRV("RunService").RenderStepped, function()
                            local pos = UserInputService:GetMouseLocation()
                            local abs = popup.AbsolutePosition
                            local sz = popup.AbsoluteSize
                            local inside = pos.X >= abs.X and pos.X <= abs.X+sz.X and pos.Y >= abs.Y and pos.Y <= abs.Y+sz.Y
                            local btnAbs = infoBtn.AbsolutePosition
                            local btnSz = infoBtn.AbsoluteSize
                            local insideBtn = pos.X >= btnAbs.X and pos.X <= btnAbs.X+btnSz.X and pos.Y >= btnAbs.Y and pos.Y <= btnAbs.Y+btnSz.Y
                            if not inside and not insideBtn then
                                hide(); con:Disconnect()
                            end
                        end)
                    end)
                    infoBtn.MouseButton1Click:Connect(function()
                        if showing then hide() else show() end
                    end)
                    
                    y = y + 8
                end
                local function nextY(h) local o=y; y=y+h+6; return o end
                
                local function registerSearch(text, searchType)
                    if not text or text == "" then return end
                    Library._searchEntries[#Library._searchEntries+1] = {
                        textLower = string.lower(text), 
                        category = Category, 
                        page = Page, 
                        groupFrame = gFrame,
                        originalText = text,
                        searchType = searchType or "control"
                    }
                end
                
                
                registerSearch(gName, "group")
                registerSearch(Category.Name, "category") 
                registerSearch(Page.Name, "page")
                
                Page.AddBlock = Page.AddPage
                if desc and desc ~= "" then
                    registerSearch(desc, "description")
                end
                
                function Group:AddToggle(o)
                    o = o or {}
                    local label = tostring(o.Name or "Toggle")
                    local default = (o.Default == true)
                    local cb = o.Callback
                    local id = o.Flag and tostring(o.Flag) or ("%s/%s/%s/%s/%s"):format(Window.Name, Category.Name, Page.Name, Group.Name, label)
                    local row = Create("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1,-2,0,32), Position = UDim2.fromOffset(0,nextY(32)), Parent = gFrame})
                    local container = Create("TextButton", {BackgroundTransparency = 1, AutoButtonColor = false, Text = "", Size = UDim2.new(1,0,1,0), Parent = row})
                    local labelWidth = 0.44
                    Create("TextLabel", {BackgroundTransparency = 1, Size = UDim2.new(labelWidth,-6,1,0), Text = label, Font = Fonts.Medium, TextSize = 13, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, Parent = container})
                    local shell = Create("Frame", {BackgroundColor3 = Color3.fromRGB(50,50,50), Size = UDim2.fromOffset(40,18), AnchorPoint = Vector2.new(1,0.5), Position = UDim2.new(1,0,0.5,0), Parent = container})
                    local shellCorner = Create("UICorner", {CornerRadius = UDim.new(0,4), Parent = shell})
                    local recess = Create("Frame", {BackgroundColor3 = Theme.Bg, Size = UDim2.fromOffset(36,14), Position = UDim2.fromOffset(2,2), Parent = shell})
                    local recessCorner = Create("UICorner", {CornerRadius = UDim.new(0,4), Parent = recess})
                    pcall(function() shell:SetAttribute("DendriteNoBgImage", true) end)
                    pcall(function() recess:SetAttribute("DendriteNoBgImage", true) end)
                    local accentFill = Create("Frame", {BackgroundColor3 = Theme.Accent, BackgroundTransparency = 1, Size = UDim2.fromScale(1,1), Parent = shell})
                    local accentCorner = Create("UICorner", {CornerRadius = UDim.new(0,4), Parent = accentFill})
                    pcall(function() accentFill:SetAttribute("DendriteNoBgImage", true) end)
                    local knob = Create("Frame", {BackgroundColor3 = Theme.Scrollbar, Size = UDim2.fromOffset(12,12), Position = UDim2.new(0,4,0.5,0), AnchorPoint = Vector2.new(0,0.5), Parent = shell})
                    local knobCorner = Create("UICorner", {CornerRadius = UDim.new(1,0), Parent = knob})
                    local shellStroke = Create("UIStroke", {Color = Theme.Stroke, Thickness = 1, Transparency = 0.45, Parent = shell})
                    local shellHighlight = Create("Frame", {BackgroundColor3 = Color3.fromRGB(255,255,255), BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, -8, 0, 1), Position = UDim2.fromOffset(4, 3), Parent = shell})
                    local highlightCorner = Create("UICorner", {CornerRadius = UDim.new(0,4), Parent = shellHighlight})

                    local function toggleMetrics()
                        if Library and Library.GetRoundToggles and Library:GetRoundToggles() then
                            return { corner = UDim.new(1, 0), knobSize = UDim2.fromOffset(14, 14), offX = 3, onX = -17 }
                        end
                        return { corner = UDim.new(0, 4), knobSize = UDim2.fromOffset(12, 12), offX = 4, onX = -16 }
                    end

                    local function isRoundToggleStyle()
                        return Library and Library.GetRoundToggles and Library:GetRoundToggles()
                    end

                    local function togglePalette(isOn)
                        if isOn then
                            return Color3.fromRGB(50,50,50), Theme.Bg, Theme.Accent, Theme.Text, Theme.Stroke, 1, 0
                        end
                        return isRoundToggleStyle() and Theme.Bg or Color3.fromRGB(50,50,50), Theme.Bg, Theme.Accent, Theme.Scrollbar, Theme.Stroke, 1, 1
                    end

                    local Toggle
                    local function applyToggleStyle(immediate)
                        local m = toggleMetrics()
                        shellCorner.CornerRadius = m.corner
                        recessCorner.CornerRadius = m.corner
                        accentCorner.CornerRadius = m.corner
                        highlightCorner.CornerRadius = m.corner
                        knobCorner.CornerRadius = UDim.new(1,0)
                        local cur = (Toggle and Toggle._value == true) and true or false
                        local targetPos = cur and UDim2.new(1, m.onX, 0.5, 0) or UDim2.new(0, m.offX, 0.5, 0)
                        local track, recessColor, accentColor, knobColor, strokeColor, highlightT, accentT = togglePalette(cur)
                        local recessT = isRoundToggleStyle() and 1 or 0
                        if immediate then
                            knob.Size = m.knobSize
                            knob.Position = targetPos
                            shell.BackgroundColor3 = track
                            recess.BackgroundColor3 = recessColor
                            recess.BackgroundTransparency = recessT
                            accentFill.BackgroundColor3 = accentColor
                            accentFill.BackgroundTransparency = accentT
                            knob.BackgroundColor3 = knobColor
                            shellStroke.Color = strokeColor
                            shellHighlight.BackgroundTransparency = highlightT
                        else
                            T(knob, 0.16, {Size = m.knobSize, Position = targetPos, BackgroundColor3 = knobColor}):Play()
                            T(shell, 0.16, {BackgroundColor3 = track}):Play()
                            T(recess, 0.16, {BackgroundColor3 = recessColor, BackgroundTransparency = recessT}):Play()
                            T(accentFill, 0.22, {BackgroundColor3 = accentColor, BackgroundTransparency = accentT}):Play()
                            T(shellStroke, 0.2, {Color = strokeColor}):Play()
                            T(shellHighlight, 0.18, {BackgroundTransparency = highlightT}):Play()
                        end
                    end

                    Toggle = { id = id, _value = default, _signal = Signal(), _row = row, _skipConfig = o.SkipConfig == true }
                    function Toggle:Get() return self._value end
                    function Toggle:Set(v, silent)
                        v = (v == true)
                        self._value = v
                        applyToggleStyle(false)
                        if not silent then if type(cb)=="function" then pcall(cb,v) end Toggle._signal:Fire(v) end
                    end
                    function Toggle:OnChanged(fn) return self._signal:Connect(fn) end
                    container.MouseButton1Click:Connect(function() Toggle:Set(not Toggle._value) end)
                    container.MouseEnter:Connect(function()
                        local hoverColor = isRoundToggleStyle() and Theme.Bg:Lerp(Color3.fromRGB(255,255,255), 0.06) or Color3.fromRGB(58,58,58)
                        T(shell,0.15,{BackgroundColor3 = hoverColor}):Play()
                    end)
                    container.MouseLeave:Connect(function()
                        applyToggleStyle(false)
                    end)
                    if Library and Library._registerToggleStyleListener then
                        Library:_registerToggleStyleListener(function(_, immediate)
                            applyToggleStyle(immediate)
                        end)
                    else
                        applyToggleStyle(true)
                    end
                    Toggle:Set(default,true)
                    Toggle._configNotify = function(self)
                        if type(cb) == "function" then cb(self:Get()) end
                        self._signal:Fire(self:Get())
                    end
                    Library:_registerControl(Toggle)
                    table.insert(Group._controls, Toggle)
                    registerSearch(label)
                    return Toggle
                end
                
                function Group:AddButton(o)
                    o = o or {}
                    local label = tostring(o.Name or "Button")
                    local cb = o.Callback
                    local compact = o.Compact == true
                    local h = compact and 28 or 32
                    local row = Create("TextButton", {BackgroundColor3 = Theme.Button, AutoButtonColor = false, Size = UDim2.new(1,0,0,h), Position = UDim2.fromOffset(0,nextY(h)), Text = "", Font = Fonts.Medium, TextSize = 13, TextColor3 = Theme.Text, Parent = gFrame}, {
                        Create("UICorner", {CornerRadius = UDim.new(0,4)}),
                        Create("UIStroke", {Name = "Stroke", Color = Theme.Stroke, Thickness = 1, Transparency = 0.45}),
                        Create("UIPadding", {PaddingLeft = UDim.new(0,10), PaddingRight = UDim.new(0,10)})
                    })
                    Create("TextLabel", {BackgroundTransparency = 1, Size = UDim2.new(1,0,1,0), Text = label, Font = Fonts.Medium, TextSize = 13, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, Parent = row})
                    local bar = Create("Frame", {BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Size = UDim2.new(0,0,0,2), AnchorPoint = Vector2.new(0,1), Position = UDim2.new(0,0,1,0), BackgroundTransparency = 0.15, Parent = row})
                    local function hover(on)
                        if on then
                            T(row,0.11,{BackgroundColor3 = Theme.Hover}):Play()
                            T(row.Stroke,0.14,{Transparency = 0.25}):Play()
                        else
                            T(row,0.11,{BackgroundColor3 = Theme.Button}):Play()
                            T(row.Stroke,0.14,{Transparency = 0.45}):Play()
                        end
                    end
                    row.MouseEnter:Connect(function() hover(true) end)
                    row.MouseLeave:Connect(function() hover(false) end)
                    row.MouseButton1Click:Connect(function()
                        if type(cb)=="function" then pcall(cb) end
                        
                        bar.BackgroundTransparency = 0.15
                        bar.Size = UDim2.new(0,0,0,2)
                        local tween1 = T(bar,0.18,{Size = UDim2.new(1,0,0,2)})
                        tween1:Play()
                        tween1.Completed:Connect(function()
                            local tween2 = T(bar,0.18,{Size = UDim2.new(0,0,0,2)})
                            tween2:Play()
                            tween2.Completed:Connect(function()
                                bar.BackgroundTransparency = 1
                            end)
                        end)
                    end)
                    local Button = { id = ("%s/%s/%s/%s/%s"):format(Window.Name, Category.Name, Page.Name, Group.Name, label), _skipConfig = o.SkipConfig == true }
                    Library:_registerControl(Button)
                    table.insert(Group._controls, Button)
                    registerSearch(label)
                    return Button
                end
                
                function Group:AddSlider(o)
                    o = o or {}
                    local label = tostring(o.Name or "Slider")
                    local min = tonumber(o.Min) or 0
                    local max = tonumber(o.Max) or 100
                    if max == min then max = min + 1 end
                    local default = tonumber(o.Default or min)
                    local step = tonumber(o.Step or 1)
                    local cb = o.Callback
                    local precise = o.Precise == true
                    local id = o.Flag and tostring(o.Flag) or ("%s/%s/%s/%s/%s"):format(Window.Name, Category.Name, Page.Name, Group.Name, label)
                    
                    local rowHeight = 46
                    local row = Create("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1,-2,0,rowHeight), Position = UDim2.fromOffset(0,nextY(rowHeight)), Parent = gFrame})
                    
                    local labelText = Create("TextLabel", {BackgroundTransparency = 1, Size = UDim2.new(1, -80, 0, 18), Position = UDim2.new(0,0,0,0), Text = label, Font = Fonts.Medium, TextSize = 13, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, Parent = row})
                    
                    local valueBox = Create("TextBox", {BackgroundColor3 = Theme.Button, Text = tostring(default), Font = Fonts.Medium, TextSize = 12, TextColor3 = Theme.SubText, Size = UDim2.new(0,64,0,18), Position = UDim2.new(1,-66,0,0), AnchorPoint = Vector2.new(0,0), ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = false, MultiLine = false, TextTruncate = Enum.TextTruncate.None, ClipsDescendants = true, Parent = row})
                    Create("UIPadding", {PaddingLeft = UDim.new(0,3), PaddingRight = UDim.new(0,3), Parent = valueBox})
                    Create("UICorner", {CornerRadius = UDim.new(0,4), Parent = valueBox})
                    local vbStroke = Create("UIStroke", {Color = Theme.Stroke, Thickness = 1, Transparency = 0.45, Parent = valueBox})
                    
                    local bar = Create("Frame", {Active = true, BackgroundColor3 = Color3.fromRGB(30,32,31), Size = UDim2.new(1,0,0,6), Position = UDim2.new(0,0,0,26), Parent = row}, {Create("UICorner", {CornerRadius = UDim.new(1,0)})})
                    local barStroke = Create("UIStroke", {Color = Theme.Stroke, Thickness = 1, Transparency = 0.6, Parent = bar})

                    local barHit = Create("Frame", {
                        Active = true,
                        BackgroundTransparency = 1,
                        Size = UDim2.new(1, 0, 0, 18),
                        AnchorPoint = Vector2.new(0, 0.5),
                        Position = UDim2.new(0, 0, 0.5, 0),
                        ZIndex = bar.ZIndex + 2,
                        Parent = bar,
                    })

                    local KNOB_HIT = 18
                    local KNOB_W, KNOB_H = 6, 14
                    local KNOB_HIT_INSET = math.floor(KNOB_HIT/2)
                    local KNOB_VIS_INSET = math.floor(KNOB_W/2)
                    
                    local dragPulse = Create("Frame", {BackgroundColor3 = Theme.Accent, BackgroundTransparency = 1, Size = UDim2.new(1,0,1,0), Parent = bar})
                    Create("UICorner", {CornerRadius = UDim.new(1,0), Parent = dragPulse})
                    dragPulse.ZIndex = bar.ZIndex + 1
                    local fill = Create("Frame", {BackgroundColor3 = Theme.Accent, Size = UDim2.new(0,0,1,0), Parent = bar}, {Create("UICorner", {CornerRadius = UDim.new(1,0)})})
                    local gradient = Instance.new("UIGradient")
                    gradient.Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, Theme.Accent),
                        ColorSequenceKeypoint.new(0.5, Theme.Accent2),
                        ColorSequenceKeypoint.new(1, Theme.Accent)
                    })
                    gradient.Rotation = 0
                    gradient.Parent = fill

                    gradient.Offset = Vector2.new(0, 0)
                    local knobHit = Create("Frame", {Active = true, BackgroundTransparency = 1, Size = UDim2.fromOffset(KNOB_HIT,KNOB_HIT), AnchorPoint = Vector2.new(0.5,0.5), Position = UDim2.new(0,KNOB_VIS_INSET,0.5,0), Parent = bar})
                    local knob = Create("Frame", {BackgroundColor3 = Theme.Panel, Size = UDim2.fromOffset(KNOB_W,KNOB_H), AnchorPoint = Vector2.new(0.5,0.5), Position = UDim2.fromScale(0.5,0.5), Parent = knobHit}, {Create("UICorner", {CornerRadius = UDim.new(1,0)})})
                    local knobStroke = Create("UIStroke", {Color = Theme.Stroke, Thickness = 1, Transparency = 0.35, Parent = knob})
                    local knobStripe = Create("Frame", {BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.15, Size = UDim2.fromOffset(2, math.max(6, KNOB_H - 6)), AnchorPoint = Vector2.new(0.5,0.5), Position = UDim2.fromScale(0.5,0.5), Parent = knob}, {Create("UICorner", {CornerRadius = UDim.new(1,0)})})
                    
                    local sheen = Create("Frame", {BackgroundColor3 = Color3.fromRGB(255,255,255), BackgroundTransparency = 0.85, Size = UDim2.new(0,0,1,0), Parent = fill})
                    Create("UICorner", {CornerRadius = UDim.new(1,0), Parent = sheen})
                    
                    knobHit.ZIndex = 9
                    knob.ZIndex = 9
                    
                    
                    
                    local function hover(on)
                        if on then
                            T(bar,0.16,{BackgroundColor3 = Color3.fromRGB(36,40,38)}):Play()
                            T(barStroke,0.18,{Transparency = 0.35}):Play()
                            T(knobStroke,0.18,{Transparency = 0.10}):Play()
                            T(knobStripe,0.18,{BackgroundTransparency = 0.0}):Play()
                        else
                            T(bar,0.20,{BackgroundColor3 = Color3.fromRGB(30,32,31)}):Play()
                            T(barStroke,0.20,{Transparency = 0.6}):Play()
                            T(knobStroke,0.20,{Transparency = 0.25}):Play()
                            T(knobStripe,0.20,{BackgroundTransparency = 0.15}):Play()
                        end
                    end
                    barHit.MouseEnter:Connect(function() hover(true) end)
                    barHit.MouseLeave:Connect(function() hover(false) end)
                    knobHit.MouseEnter:Connect(function() hover(true) end)
                    
                    local dragging, fine = false, false
                    
                    local dragSinkAction = sanitize(libraryName) .. "SliderDrag_" .. id
                    local function bindDragSink()
                        local keys = { Enum.KeyCode.Left, Enum.KeyCode.Right, Enum.KeyCode.Up, Enum.KeyCode.Down, Enum.KeyCode.Home, Enum.KeyCode.End, Enum.KeyCode.Return, Enum.KeyCode.KeypadEnter, Enum.KeyCode.Escape }
                        ContextActionService:BindAction(dragSinkAction, function(_, state, input)
                            if not dragging then return Enum.ContextActionResult.Pass end
                            return Enum.ContextActionResult.Sink
                        end, false, table.unpack(keys))
                    end
                    local function unbindDragSink()
                        pcall(function() ContextActionService:UnbindAction(dragSinkAction) end)
                    end
                    knobHit.MouseLeave:Connect(function() if not dragging then hover(false) end end)
                    valueBox.Focused:Connect(function() T(vbStroke,0.15,{Transparency = 0.25}):Play() end)
                    valueBox.FocusLost:Connect(function() T(vbStroke,0.18,{Transparency = 0.45}):Play() end)
                    local Slider = { id = id, _value = default }
                    function Slider:Get() return self._value end
                    local function formatValue(v)
                        if precise then
                            local s = string.format("%.3f", v)
                            s = s:gsub("0+$", "")
                            s = s:gsub("%.$", "")
                            return s
                        else
                            return tostring(math.floor(v + 0.5))
                        end
                    end
                    function Slider:Set(v, silent)
                        local num = tonumber(v)
                        if not num or num ~= num or num == math.huge or num == -math.huge then
                            return
                        end
                        
                        if precise then
                            if step and step > 0 then
                                num = Round(num, step)
                            end
                            num = Clamp(num, min, max)
                        else
                            num = Clamp(Round(num, step or 1), min, max)
                        end
                        self._value = num
                        local pct = (num - min) / (max - min)
                        local w = bar.AbsoluteSize.X
                        local usable = math.max(1, w - (KNOB_VIS_INSET*2))
                        local x = KNOB_VIS_INSET + (pct * usable)
                        fill.Size = UDim2.new(pct, 0, 1, 0)
                        knobHit.Position = UDim2.new(0, x, 0.5, 0)
                        valueBox.Text = formatValue(num)
                        if not silent and type(cb)=="function" then pcall(cb,num) end
                    end
                    
                    
                    
                    local function updateFromX(x)
                        local w = bar.AbsoluteSize.X
                        local usable = math.max(1, w - (KNOB_VIS_INSET*2))
                        local rel = (x - bar.AbsolutePosition.X - KNOB_VIS_INSET) / usable
                        rel = math.clamp(rel,0,1)
                        local raw = min + rel * (max - min)
                        if not precise then
                            Slider:Set(raw)
                        else
                            Slider:Set(raw)
                        end
                    end
                    bar:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                        Slider:Set(Slider._value, true)
                    end)
                    local function pointerX(input)
                        local ok, pos = pcall(function() return input.Position end)
                        if ok and pos then
                            return pos.X
                        end
                        return UserInputService:GetMouseLocation().X
                    end

                    local function beginDrag(input)
                        dragging = true
                        bindDragSink()
                        
                        dragPulse.BackgroundTransparency = 0.9
                        dragPulse.Size = UDim2.new(1,0,1,0)
                        T(dragPulse,0.25,{BackgroundTransparency = 1}):Play()
                        local x = pointerX(input)
                        updateFromX(x)
                    end
                    barHit.InputBegan:Connect(function(input)
                        if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
                            beginDrag(input)
                        end
                    end)
                    knobHit.InputBegan:Connect(function(input)
                        if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
                            beginDrag(input)
                        end
                    end)
                    Library:_connect(UserInputService.InputChanged, function(input)
                        if dragging and (input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then
                            local x = pointerX(input)
                            if fine then
                                
                                updateFromX(x)
                            else
                                updateFromX(x)
                            end
                        end
                    end)

                    
                    Library:_connect(UserInputService.InputEnded, function(input)
                        if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
                            if dragging then
                                
                                T(dragPulse,0.18,{BackgroundTransparency = 1}):Play()
                                unbindDragSink()
                            end
                            dragging=false
                        end
                    end)
                    Library:_connect(UserInputService.InputBegan, function(input)
                        -- Let text boxes handle cursor movement without changing slider values.
                        if UserInputService:GetFocusedTextBox() then return end
                        if input.KeyCode == Enum.KeyCode.LeftControl or input.KeyCode == Enum.KeyCode.RightControl then fine = true end
                        if dragging then return end 
                        if input.KeyCode == Enum.KeyCode.Left then
                            if fine then Slider:Set(Slider._value - (precise and (step*0.25) or step)) else Slider:Set(Slider._value - step) end
                        elseif input.KeyCode == Enum.KeyCode.Right then
                            if fine then Slider:Set(Slider._value + (precise and (step*0.25) or step)) else Slider:Set(Slider._value + step) end
                        end
                    end)
                    Library:_connect(UserInputService.InputEnded, function(input)
                        if input.KeyCode == Enum.KeyCode.LeftControl or input.KeyCode == Enum.KeyCode.RightControl then fine = false end
                    end)
                    
                    valueBox.Focused:Connect(function()
                        valueBox.TextColor3 = Theme.Text
                    end)
                    valueBox.FocusLost:Connect(function(enter)
                        valueBox.TextColor3 = Theme.SubText
                        local num = tonumber(valueBox.Text)
                        if num then
                            Slider:Set(num)
                        else
                            valueBox.Text = formatValue(Slider._value)
                        end
                    end)
                    valueBox:GetPropertyChangedSignal("Text"):Connect(function()
                        if precise then return end
                        
                        local t = valueBox.Text
                        
                        t = t:gsub("[^%d%-]", "")
                        
                        local neg = t:match("^%-") and "-" or ""
                        t = t:gsub("%-", "")
                        t = neg .. t
                        if t ~= valueBox.Text then valueBox.Text = t end
                    end)
                    
                    Slider:Set(default,true)

                    Slider._configNotify = function(self)
                        if type(cb) == "function" then cb(self:Get()) end
                    end
                    Library:_registerControl(Slider)
                    table.insert(Group._controls, Slider)
                    registerSearch(label)
                    return Slider
                end
                
                function Group:NewSlider(text, low, high, precise, callback, defaultValue, flag)
                    return Group:AddSlider({
                        Name = text,
                        Min = low,
                        Max = high,
                        Precise = precise,
                        Callback = callback,
                        Default = defaultValue,
                        Flag = flag,
                        Step = precise and ( (high - low) / 300 ) or 1,
                    })
                end
                
                function Group:AddDropdown(...)
                    local argc = select("#", ...)
                    local _first = ...
                    local o
                    if argc == 1 and type(_first) == "table" then
                        o = _first or {}
                    else
                        local labelArg, optionsArg, defaultArg, isMultiArg, cbArg, flagArg = ...
                        o = { Name = labelArg, Options = optionsArg, Default = defaultArg, Multi = isMultiArg, Callback = cbArg, Flag = flagArg }
                    end
                    o = o or {}
                    local label = tostring(o.Name or "Dropdown")
                    local options = o.Options or {}
                    local default = o.Default
                    local cb = o.Callback
                    local isMulti = (o.Multi == true) or (o.IsMulti == true)
                    
                    local enableSearch = (o.Search ~= false) and (o.Filter ~= false)
                    local placeholder = tostring(o.Placeholder or "Choose...")
                    local noTranslateValue = (o.NoTranslateValue == true)
                    local id = o.Flag and tostring(o.Flag) or ("%s/%s/%s/%s/%s"):format(Window.Name, Category.Name, Page.Name, Group.Name, label)

                    
                    local rowH = 28
                    local row = Create("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1,-2,0,rowH), Position = UDim2.fromOffset(0,nextY(rowH)), Parent = gFrame})
                    local labelWidth = 0.42
                    Create("TextLabel", {BackgroundTransparency = 1, Size = UDim2.new(labelWidth,-6,1,0), Text = label, Font = Fonts.Medium, TextSize = 13, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, Parent = row})

                    
                    local trigger = Create("TextButton", {BackgroundColor3 = Theme.Button, AutoButtonColor = false, Text = "", Size = UDim2.new(1-labelWidth,-4,1,0), Position = UDim2.new(labelWidth,4,0,0), Parent = row}, {
                        Create("UICorner", {CornerRadius = UDim.new(0,5)}),
                        Create("UIStroke", {Name = "Stroke", Color = Theme.Stroke, Thickness = 1, Transparency = 0.45}),
                        Create("UIPadding", {PaddingLeft = UDim.new(0,8), PaddingRight = UDim.new(0,0)})
                    })
                    
                    local valueLbl = Create("TextLabel", {BackgroundTransparency = 1, Size = UDim2.new(1,-18,1,0), Text = placeholder, Font = Fonts.Medium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Theme.SubText, Parent = trigger})
                    if noTranslateValue then
                        pcall(function() valueLbl:SetAttribute("DendriteNoTranslate", true) end)
                    end
                    local caret = Create("TextLabel", {BackgroundTransparency = 1, Size = UDim2.fromOffset(16,14), AnchorPoint = Vector2.new(1,0.5), Position = UDim2.new(1,-2,0.5,0), Text = "▼", Font = Fonts.Bold, TextSize = 14, TextColor3 = Theme.SubText, Parent = trigger})
                    caret.ZIndex = (trigger.ZIndex or 1) + 1

                    
                    local panel = Create("Frame", {BackgroundColor3 = Theme.Bg, BorderSizePixel = 0, Visible = false, Size = UDim2.fromOffset(0,0), ZIndex = z + 350, Parent = root}, {
                        Create("UICorner", {CornerRadius = UDim.new(0,6)}),
                        Create("UIStroke", {Name = "Stroke", Color = Theme.Stroke, Thickness = 1, Transparency = 0.35})
                    })
                    local shadow = Create("ImageLabel", {BackgroundTransparency = 1, Image = "rbxassetid://4996891970", ImageColor3 = Theme.Bg, ImageTransparency = 0.85, Size = UDim2.fromScale(1,1), ZIndex = panel.ZIndex - 1, Parent = panel})
                    shadow.ScaleType = Enum.ScaleType.Slice; shadow.SliceCenter = Rect.new(20,20,280,280)

                    
                    local innerPad = 6
                    local searchBox, listFrame, header
                    local itemHeight = 22
                    local listItemGap = 4
                    local textService = SRV("TextService")
                    local optionTextSize = isMobile and 11 or 12
                    local maxVisible = 7
                    local open = false
                    local anim = false
                    local conns = {}
                    local activeIndex = 1
                    local searchUpdateVersion = 0
                    local lastAppliedSearch = nil
                    local Dropdown = { id = id, _value = default, _values = {}, _options = {}, _filtered = {}, _itemMap = {}, _onOpen = nil, _onClose = nil, _multi = isMulti, _clickGate = false, _emptyLabel = nil, _skipConfig = o.SkipConfig == true }
                    
                    local getMouseGuiPosition

                    
                    local ctxMenu, ctxOpen = nil, false
                    local ctxBlocker = nil
                    local ctxConns = {}
                    local function ctxDisconnectAll()
                        for i = #ctxConns, 1, -1 do
                            local c = ctxConns[i]
                            if c and c.Disconnect then pcall(function() c:Disconnect() end) end
                            ctxConns[i] = nil
                        end
                    end
                    local function closeCtxMenu()
                        if not ctxOpen then return end
                        ctxOpen = false
                        if ctxBlocker and ctxBlocker.Parent then ctxBlocker:Destroy() end
                        ctxBlocker = nil
                        if ctxMenu and ctxMenu.Parent then ctxMenu:Destroy() end
                        ctxMenu = nil
                        ctxDisconnectAll()
                        if Library and Library._openDropdownCtx == closeCtxMenu then
                            Library._openDropdownCtx = nil
                        end
                    end
                    local function openCtxMenu(input)
                        if not Dropdown._multi then return end
                        
                        if ctxOpen then closeCtxMenu(); return end
                        
                        if Library and Library._openDropdownCtx and Library._openDropdownCtx ~= closeCtxMenu then
                            pcall(Library._openDropdownCtx)
                        end
                        ctxOpen = true

                        local menuZBase = 12000
                        ctxBlocker = Create("TextButton", {AutoButtonColor = false, Modal = false, BackgroundTransparency = 1, Text = "", Size = UDim2.fromScale(1,1), Position = UDim2.fromOffset(0,0), ZIndex = menuZBase, Parent = RootGui})
                        table.insert(ctxConns, ctxBlocker.MouseButton1Click:Connect(function()
                            closeCtxMenu()
                        end))
                        table.insert(ctxConns, ctxBlocker.MouseButton2Click:Connect(function()
                            closeCtxMenu()
                        end))
                        table.insert(ctxConns, ctxBlocker.TouchTap:Connect(function()
                            closeCtxMenu()
                        end))
                        
                        local textService = SRV("TextService")
                        local labelFont = Fonts.Medium
                        local labelSize = 12
                        local sidePad, vPad, gap, itemH = 10, 6, 2, 24
                        local function measure(text)
                            local sz = textService:GetTextSize(text or "", labelSize, labelFont, Vector2.new(1000, itemH))
                            return sz.X
                        end
                        local maxTextW = math.max(measure("Select All"), measure("Unselect All"))
                        local menuW = math.clamp(math.floor(maxTextW + (sidePad*2) + 8), 140, 220)
                        local finalH = vPad*2 + (itemH*2) + gap
                        ctxMenu = Create("Frame", {BackgroundColor3 = Theme.Bg, BackgroundTransparency = 0, BorderSizePixel = 0, Size = UDim2.fromOffset(menuW, 0), ZIndex = menuZBase + 1, ClipsDescendants = true, Parent = RootGui}, {
                            Create("UICorner", {CornerRadius = UDim.new(0,6)}),
                            Create("UIStroke", {Color = Theme.Stroke, Thickness = 1, Transparency = 0.40})
                        })
                        
                        local shadow2 = Create("ImageLabel", {BackgroundTransparency = 1, Image = "rbxassetid://4996891970", ImageColor3 = Theme.Bg, ImageTransparency = 0.92, Size = UDim2.fromScale(1,1), ZIndex = (ctxMenu.ZIndex or 1) - 1, Parent = ctxMenu})
                        shadow2.ScaleType = Enum.ScaleType.Slice; shadow2.SliceCenter = Rect.new(20,20,280,280)
                        
                        local content = Create("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, -(sidePad*2), 1, -(vPad*2)), Position = UDim2.fromOffset(sidePad, vPad), ZIndex = ctxMenu.ZIndex + 1, Parent = ctxMenu}, {
                            Create("UIListLayout", {Padding = UDim.new(0, gap), SortOrder = Enum.SortOrder.LayoutOrder})
                        })
                        local function makeItem(text, onClick)
                            local btn = Create("TextButton", {AutoButtonColor = false, BackgroundTransparency = 0, BackgroundColor3 = Theme.Bg, Size = UDim2.new(1, 0, 0, itemH), Text = "", ZIndex = content.ZIndex + 1, Parent = content}, {
                                Create("UICorner", {CornerRadius = UDim.new(0,4)}),
                                Create("UIPadding", {PaddingLeft = UDim.new(0,8), PaddingRight = UDim.new(0,8)})
                            })
                            Create("TextLabel", {BackgroundTransparency = 1, Size = UDim2.new(1,0,1,0), Position = UDim2.fromOffset(0,0), Text = text, Font = labelFont, TextSize = labelSize, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Theme.Text, Parent = btn})
                            btn.MouseEnter:Connect(function()
                                T(btn,0.10,{BackgroundColor3 = Theme.Hover}):Play()
                            end)
                            btn.MouseLeave:Connect(function()
                                T(btn,0.10,{BackgroundColor3 = Theme.Bg}):Play()
                            end)
                            if btn.Activated then
                                table.insert(ctxConns, btn.Activated:Connect(function()
                                    closeCtxMenu()
                                    onClick()
                                end))
                            else
                                table.insert(ctxConns, btn.MouseButton1Click:Connect(function()
                                    closeCtxMenu()
                                    onClick()
                                end))
                            end
                            return btn
                        end
                        makeItem("Select All", function() 
                            task.defer(function() Dropdown:SelectAll() end)
                        end)
                        makeItem("Unselect All", function() 
                            task.defer(function() Dropdown:UnselectAll() end)
                        end)
                        
                        local tAbs = trigger.AbsolutePosition
                        local tSz = trigger.AbsoluteSize
                        local rootAbs = RootGui.AbsolutePosition
                        local rootSz = RootGui.AbsoluteSize
                        local menuH = finalH
                        local px = (tAbs.X - rootAbs.X) + tSz.X - menuW
                        local py = (tAbs.Y - rootAbs.Y) - menuH - 6
                        if px < 4 then px = 4 end
                        if px + menuW > rootSz.X - 4 then px = rootSz.X - menuW - 4 end
                        if py < 4 then py = (tAbs.Y - rootAbs.Y) + tSz.Y + 6 end
                        if py + menuH > rootSz.Y - 4 then py = rootSz.Y - menuH - 4 end
                        ctxMenu.Position = UDim2.fromOffset(px, py)
                        
                        ctxMenu.Size = UDim2.fromOffset(menuW, 0)
                        local openTw = T(ctxMenu, 0.16, {Size = UDim2.fromOffset(menuW, finalH), BackgroundTransparency = 0})
                        openTw:Play()
                        
                        table.insert(ctxConns, UserInputService.InputBegan:Connect(function(inp)
                            if not ctxOpen or not ctxMenu or not ctxMenu.Parent then return end
                            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.MouseButton2 or inp.UserInputType == Enum.UserInputType.Touch then
                                
                                local m
                                if inp and (inp.UserInputType == Enum.UserInputType.Touch) then
                                    m = Vector2.new(inp.Position.X, inp.Position.Y)
                                else
                                    m = UserInputService:GetMouseLocation()
                                end
                                local ok, inset = pcall(function()
                                    return SRV("GuiService"):GetGuiInset()
                                end)
                                if ok and typeof(inset) == "Vector2" then
                                    m = Vector2.new(m.X, m.Y - inset.Y)
                                end
                                local p = ctxMenu.AbsolutePosition; local s = ctxMenu.AbsoluteSize
                                local inside = m.X >= p.X and m.X <= p.X+s.X and m.Y >= p.Y and m.Y <= p.Y+s.Y
                                if not inside then closeCtxMenu() end
                            elseif inp.KeyCode == Enum.KeyCode.Escape then
                                closeCtxMenu()
                            end
                        end))
                        
                        table.insert(ctxConns, trigger:GetPropertyChangedSignal("Visible"):Connect(function()
                            if ctxOpen and trigger.Visible == false then closeCtxMenu() end
                        end))
                        table.insert(ctxConns, trigger.AncestryChanged:Connect(function()
                            if ctxOpen and not trigger:IsDescendantOf(root) then closeCtxMenu() end
                        end))
                        if Library then Library._openDropdownCtx = closeCtxMenu end
                    end

                    local function refreshLabelFromSelection()
                        local function maybeTranslateText(str)
                            if noTranslateValue then return str end
                            local lang = Library and Library._translationLang
                            if not lang or lang == "" or lang == "en" then return str end
                            local cache = Library._translationCache or {}
                            Library._translationCache = cache
                            local key = tostring(str) .. "|" .. tostring(lang)
                            local trans = cache[key]
                            if trans then return trans end

                            task.spawn(function()
                                local ok, res = pcall(function()
                                    return translate(tostring(str), "en", tostring(lang))
                                end)
                                local out = (ok and res) or tostring(str)
                                if not out or out == "" then out = tostring(str) end
                                cache[key] = out
                                task.defer(function()
                                    pcall(refreshLabelFromSelection)
                                end)
                            end)
                            return str
                        end
                        if Dropdown._multi then
                            local selectedTexts = {}
                            for _, opt in ipairs(Dropdown._options) do
                                if Dropdown._values[tostring(opt)] then table.insert(selectedTexts, maybeTranslateText(tostring(opt))) end
                            end
                            local count = #selectedTexts
                            if count == 0 then
                                valueLbl.Text = maybeTranslateText(placeholder); valueLbl.TextColor3 = Theme.SubText
                            else
                                if count <= 2 then
                                    valueLbl.Text = table.concat(selectedTexts, ", ")
                                else
                                    valueLbl.Text = ("%d selected"):format(count)
                                end
                                valueLbl.TextColor3 = Theme.Text
                            end
                        else
                            if Dropdown._value == nil then
                                valueLbl.Text = maybeTranslateText(placeholder); valueLbl.TextColor3 = Theme.SubText
                            else
                                valueLbl.Text = maybeTranslateText(tostring(Dropdown._value)); valueLbl.TextColor3 = Theme.Text
                            end
                        end
                    end

                    local function disconnectAll()
                        for i = #conns, 1, -1 do
                            local c = conns[i]
                            if c and c.Disconnect then pcall(function() c:Disconnect() end) end
                            conns[i] = nil
                        end
                    end
                    local function normalizedSearchTerm()
                        if not (enableSearch and searchBox) then return "" end
                        local raw = tostring(searchBox.Text or "")
                        local trimmed = raw:match("^%s*(.-)%s*$") or ""
                        return trimmed:lower()
                    end
                    local function source()
                        if normalizedSearchTerm() ~= "" then
                            return Dropdown._filtered
                        end
                        return Dropdown._options
                    end
                    local function clamp(v, lo, hi) if v < lo then return lo elseif v > hi then return hi else return v end end
                    local function getOptionTextWidth()
                        local triggerWidth = trigger.AbsoluteSize.X
                        if triggerWidth <= 0 then
                            local rootWidth = root.AbsoluteSize.X
                            triggerWidth = math.max(120, math.floor((rootWidth - 24) * (1 - labelWidth)) - 4)
                        end
                        return math.max(72, triggerWidth - (innerPad * 2) - 40)
                    end
                    local function measureOptionTextHeight(textValue)
                        if not isMobile then return itemHeight end
                        local bounds = textService:GetTextSize(tostring(textValue or ""), optionTextSize, Fonts.Medium, Vector2.new(getOptionTextWidth(), math.huge))
                        return math.max(itemHeight, bounds.Y + 8)
                    end
                    local function layoutOptionText(item, textLabel, displayText)
                        if not (item and textLabel) then return itemHeight end
                        local optionHeight = measureOptionTextHeight(displayText)
                        item.Size = UDim2.new(1,0,0,optionHeight)
                        if isMobile then
                            local textHeight = math.max(optionHeight - 8, textService:GetTextSize(tostring(displayText or ""), optionTextSize, Fonts.Medium, Vector2.new(getOptionTextWidth(), math.huge)).Y)
                            textLabel.Size = UDim2.new(1,-24,0,textHeight)
                            textLabel.Position = UDim2.fromOffset(22, math.max(0, math.floor((optionHeight - textHeight) * 0.5)))
                            textLabel.TextWrapped = true
                            textLabel.TextTruncate = Enum.TextTruncate.None
                            textLabel.TextYAlignment = Enum.TextYAlignment.Center
                        else
                            textLabel.Size = UDim2.new(1,-24,1,0)
                            textLabel.Position = UDim2.fromOffset(22,0)
                            textLabel.TextWrapped = false
                            textLabel.TextTruncate = Enum.TextTruncate.AtEnd
                            textLabel.TextYAlignment = Enum.TextYAlignment.Center
                        end
                        return optionHeight
                    end
                    local function getRenderedListHeight()
                        return Dropdown._visibleListHeight or itemHeight
                    end
                    local function getTargetPanelHeight()
                        local searchH = enableSearch and (24 + innerPad) or 0
                        local listH = getRenderedListHeight()
                        return math.max(searchH + listH + innerPad, (innerPad * 2 + itemHeight))
                    end
                    local function positionPanel(finalH)
                        local rootAbs = root.AbsolutePosition
                        local rootSz = root.AbsoluteSize
                        local tAbs = trigger.AbsolutePosition
                        local tSz = trigger.AbsoluteSize
                        local width = tSz.X
                        local px = tAbs.X - rootAbs.X
                        px = clamp(px, 0, math.max(0, rootSz.X - width))
                        local openBelowY = (tAbs.Y - rootAbs.Y) + tSz.Y + 2
                        
                        local py = openBelowY
                        if finalH then
                            py = math.clamp(py, 4, math.max(4, rootSz.Y - finalH - 4))
                        end
                        panel.Position = UDim2.fromOffset(px, py)
                        panel.Size = UDim2.fromOffset(width, finalH or 0)
                    end
                    local function buildPanel()
                        for _, c in ipairs(panel:GetChildren()) do
                            if c:IsA("ScrollingFrame") or c:IsA("TextBox") or c:IsA("TextLabel") then
                                c:Destroy()
                            end
                        end
                        local y = innerPad
                        if enableSearch then
                            
                            local searchY = y
                            Create("TextLabel", {BackgroundTransparency = 1, Size = UDim2.fromOffset(16,24), Position = UDim2.fromOffset(innerPad, searchY), Text = "🔎", Font = Fonts.Medium, TextSize = 12, TextColor3 = Theme.SubText, TextXAlignment = Enum.TextXAlignment.Center, Parent = panel})
                            searchBox = Create("TextBox", {BackgroundColor3 = Theme.Button, ClearTextOnFocus = false, Text = "", PlaceholderText = "Search...", PlaceholderColor3 = Theme.SubText, TextColor3 = Theme.Text, Font = Fonts.Medium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.new(1, -(innerPad*2 + 16 + 6), 0, 24), Position = UDim2.fromOffset(innerPad + 16 + 6, searchY), Parent = panel}, {
                                Create("UICorner", {CornerRadius = UDim.new(0,5)}),
                                Create("UIStroke", {Color = Theme.Stroke, Thickness = 1, Transparency = 0.4})
                            })
                            y = y + 24 + innerPad
                        end
                        listFrame = Create("ScrollingFrame", {BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(innerPad, y), Size = UDim2.new(1, -innerPad*2, 1, -y - innerPad), CanvasSize = UDim2.fromOffset(0,0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 2, ScrollBarImageColor3 = Theme.Scrollbar, ZIndex = panel.ZIndex + 1, Parent = panel}, {
                            Create("UIListLayout", {Padding = UDim.new(0,listItemGap), SortOrder = Enum.SortOrder.LayoutOrder})
                        })
                    end
                    local function updateSelection()
                        if Dropdown._multi then
                            for key, ref in pairs(Dropdown._itemMap) do
                                if ref and ref.dot then ref.dot.Visible = (Dropdown._values[key] == true) end
                            end
                        else
                            local cur = tostring(Dropdown._value)
                            for key, ref in pairs(Dropdown._itemMap) do
                                if ref and ref.dot then ref.dot.Visible = (key == cur) end
                            end
                        end
                    end
                    local function ensureVisible(index)
                        local layout = listFrame:FindFirstChildOfClass("UIListLayout")
                        if not layout then return end
                        local children = listFrame:GetChildren()
                        local items = {}
                        for _, c in ipairs(children) do if c:IsA("TextButton") then table.insert(items, c) end end
                        local item = items[index]
                        if not item then return end
                        local top = item.AbsolutePosition.Y - listFrame.AbsolutePosition.Y
                        local bottom = top + item.AbsoluteSize.Y
                        local viewTop = listFrame.CanvasPosition.Y
                        local viewBottom = viewTop + listFrame.AbsoluteWindowSize.Y
                        if top < viewTop then
                            listFrame.CanvasPosition = Vector2.new(0, top)
                        elseif bottom > viewBottom then
                            listFrame.CanvasPosition = Vector2.new(0, bottom - listFrame.AbsoluteWindowSize.Y)
                        end
                    end
                    local function renderItems()
                        local lang = Library and Library._translationLang
                        local activeQuery = normalizedSearchTerm()
                        local doTranslate = (lang and lang ~= "" and lang ~= "en" and activeQuery == "")
                        local cache = Library._translationCache or {}
                        Library._translationCache = cache
                        Dropdown._translateGen = (Dropdown._translateGen or 0) + 1
                        local myGen = Dropdown._translateGen
                        local myNonce = (Library and Library._translationNonce) or 0
                        local myLang = tostring(lang or "en")
                        local pending = {}
                        local refs = {}

                        if Dropdown._emptyLabel and Dropdown._emptyLabel.Parent then
                            Dropdown._emptyLabel:Destroy()
                        end
                        Dropdown._emptyLabel = nil
                        for _, c in ipairs(listFrame:GetChildren()) do
                            if c:IsA("TextButton") or c:IsA("TextLabel") then
                                c:Destroy()
                            end
                        end
                        Dropdown._itemMap = {}
                        local src = source()
                        local visibleCount = math.min(#src, maxVisible)
                        local visibleHeight = 0
                        for _, val in ipairs(src) do
                            local item = Create("TextButton", {AutoButtonColor = false, BackgroundColor3 = Theme.Button, Size = UDim2.new(1,0,0,itemHeight), Text = "", Parent = listFrame, ZIndex = panel.ZIndex + 2}, {
                                Create("UICorner", {CornerRadius = UDim.new(0,5)}),
                                Create("UIStroke", {Name = "Stroke", Color = Theme.Stroke, Thickness = 1, Transparency = 0.45}),
                                Create("UIPadding", {PaddingLeft = UDim.new(0,8), PaddingRight = UDim.new(0,8)})
                            })
                            
                            local radio = Create("Frame", {BackgroundTransparency = 1, Size = UDim2.fromOffset(16,16), AnchorPoint = Vector2.new(0,0.5), Position = UDim2.new(0,0,0.5,0), Parent = item})
                            local ring = Create("Frame", {BackgroundColor3 = Theme.Bg, Size = UDim2.fromOffset(16,16), Position = UDim2.fromOffset(0,0), Parent = radio})
                            Create("UICorner", {CornerRadius = UDim.new(1,0), Parent = ring})
                            Create("UIStroke", {Color = Theme.Stroke, Thickness = 1, Transparency = 0.45, Parent = ring})
                            local dot = Create("Frame", {BackgroundColor3 = Theme.Accent, Size = UDim2.fromOffset(8,8), AnchorPoint = Vector2.new(0.5,0.5), Position = UDim2.new(0.5,0,0.5,0), Parent = ring})
                            Create("UICorner", {CornerRadius = UDim.new(1,0), Parent = dot})
                            dot.Visible = (Dropdown._multi and Dropdown._values[tostring(val)] == true) or (tostring(Dropdown._value) == tostring(val))
                            local origText = tostring(val)
                            local shownText = origText
                            if doTranslate then
                                local k = origText .. "|" .. tostring(lang)
                                if cache[k] then
                                    shownText = cache[k]
                                else
                                    table.insert(pending, origText)
                                end
                            end
                            local text = Create("TextLabel", {
                                BackgroundTransparency = 1,
                                Size = UDim2.new(1,-24,1,0),
                                Position = UDim2.fromOffset(22,0),
                                Text = shownText,
                                Font = Fonts.Medium,
                                TextSize = optionTextSize,
                                TextScaled = false,
                                TextColor3 = Theme.Text,
                                TextXAlignment = Enum.TextXAlignment.Left,
                                Parent = item
                            })
                            local itemRowHeight = layoutOptionText(item, text, shownText)
                            if visibleCount > 0 and _ <= visibleCount then
                                if visibleHeight > 0 then visibleHeight = visibleHeight + listItemGap end
                                visibleHeight = visibleHeight + itemRowHeight
                            end
                            if doTranslate then
                                local k = origText .. "|" .. tostring(lang)
                                if not cache[k] then
                                    refs[origText] = refs[origText] or {}
                                    table.insert(refs[origText], {label = text, item = item})
                                end
                            end
                            item.MouseEnter:Connect(function()
                                T(item,0.12,{BackgroundColor3 = Theme.Hover}):Play()
                                local stroke = item:FindFirstChild("Stroke")
                                if stroke then T(stroke,0.12,{Transparency = 0.35}):Play() end
                            end)
                            item.MouseLeave:Connect(function()
                                T(item,0.12,{BackgroundColor3 = Theme.Button}):Play()
                                local stroke = item:FindFirstChild("Stroke")
                                if stroke then T(stroke,0.12,{Transparency = 0.45}):Play() end
                            end)
                            local function selectUI()
                                if Dropdown._multi then
                                    if Dropdown._clickGate then return end
                                    Dropdown._clickGate = true
                                    Dropdown:Set(val)
                                    task.delay(0.08, function()
                                        Dropdown._clickGate = false
                                    end)
                                else
                                    Dropdown:Set(val)
                                end
                            end
                            
                            
                            local hit = Create("TextButton", {BackgroundTransparency = 1, AutoButtonColor = false, Text = "", Size = UDim2.new(1,0,1,0), Position = UDim2.fromOffset(0,0), Parent = item})
                            hit.ZIndex = (item.ZIndex or 1) + 100
                            if hit.Activated then
                                hit.Activated:Connect(selectUI)
                            else
                                
                                hit.MouseButton1Click:Connect(selectUI)
                            end
                            local key = tostring(val)
                            Dropdown._itemMap[key] = {item = item, dot = dot}
                        end
                        Dropdown._visibleListHeight = (visibleHeight > 0 and visibleHeight) or itemHeight
                        if doTranslate and #pending > 0 then
                            task.spawn(function()
                                local results = batchTranslate(pending, "en", myLang)

                                if not (Library and Library._translationLang == myLang and (Library._translationNonce or 0) == myNonce) then
                                    return
                                end
                                if not (Dropdown and Dropdown._translateGen == myGen) then
                                    return
                                end

                                for orig, out in pairs(results or {}) do
                                    local k = tostring(orig) .. "|" .. myLang
                                    local v = out
                                    if not v or v == "" then v = tostring(orig) end
                                    cache[k] = v
                                    local list = refs[orig]
                                    if list then
                                        for _, ref in ipairs(list) do
                                            local lbl = ref and ref.label
                                            local item = ref and ref.item
                                            if lbl and lbl.Parent then
                                                pcall(function() lbl.Text = v end)
                                                pcall(function() layoutOptionText(item, lbl, v) end)
                                            end
                                        end
                                    end
                                end
                                task.defer(function()
                                    if open and panel and panel.Parent and panel.Visible then
                                        local targetH = getTargetPanelHeight()
                                        positionPanel(targetH)
                                    end
                                    pcall(refreshLabelFromSelection)
                                end)
                            end)
                        end
                        if #src == 0 then
                            local emptyText = "No matches"
                            local shownEmpty = emptyText
                            if doTranslate then
                                local k = emptyText .. "|" .. myLang
                                if cache[k] then
                                    shownEmpty = cache[k]
                                end
                            end
                            local empty = Create("TextLabel", {BackgroundTransparency = 1, Size = UDim2.new(1,0,0,itemHeight), Text = shownEmpty, Font = Fonts.Medium, TextSize = 12, TextColor3 = Theme.SubText, TextXAlignment = Enum.TextXAlignment.Center, Parent = listFrame, ZIndex = panel.ZIndex + 2})
                            Dropdown._emptyLabel = empty
                            if doTranslate then
                                local k = emptyText .. "|" .. myLang
                                if not cache[k] then
                                    task.spawn(function()
                                        local results = batchTranslate({emptyText}, "en", myLang)

                                        if not (Library and Library._translationLang == myLang and (Library._translationNonce or 0) == myNonce) then
                                            return
                                        end
                                        if not (Dropdown and Dropdown._translateGen == myGen) then
                                            return
                                        end

                                        local out = results and results[emptyText]
                                        if out and out ~= "" then
                                            cache[k] = out
                                            if empty and empty.Parent then
                                                pcall(function() empty.Text = out end)
                                            end
                                        end
                                    end)
                                end
                            end
                            Dropdown._visibleListHeight = itemHeight
                        end
                        listFrame.CanvasPosition = Vector2.new(0,0)
                    end

                    
                    getMouseGuiPosition = function(input)
                        local pos
                        if input and (input.UserInputType == Enum.UserInputType.Touch) then
                            pos = Vector2.new(input.Position.X, input.Position.Y)
                            return pos
                        else
                            pos = UserInputService:GetMouseLocation()
                        end
                        
                        local ok, inset = pcall(function()
                            return SRV("GuiService"):GetGuiInset()
                        end)
                        if ok and typeof(inset) == "Vector2" then
                            return Vector2.new(pos.X, pos.Y - inset.Y)
                        end
                        return pos
                    end

                    local function openPanel()
                        if open or anim then return end
                        anim = true; open = true
                        T(trigger,0.12,{BackgroundColor3 = Theme.Hover}):Play()
                        local tStroke = trigger:FindFirstChild("Stroke")
                        if tStroke then T(tStroke,0.12,{Transparency = 0.35}):Play() end
                        T(caret,0.16,{TextColor3 = Theme.Text}):Play(); caret.Text = "▲"

                        closeCtxMenu() 
                        buildPanel(); Dropdown._filtered = {}; renderItems();
                        panel.Visible = true; panel.ClipsDescendants = true

                        local targetH = getTargetPanelHeight()
                        positionPanel(targetH)
                        panel.Size = UDim2.fromOffset(panel.AbsoluteSize.X, 0)
                        local tw = T(panel,0.18,{Size = UDim2.fromOffset(panel.AbsoluteSize.X, targetH)})
                        tw:Play(); tw.Completed:Connect(function() anim = false if type(Dropdown._onOpen)=="function" then pcall(Dropdown._onOpen) end end)

                        if enableSearch and searchBox then
                            searchUpdateVersion = 0
                            lastAppliedSearch = nil
                            table.insert(conns, searchBox:GetPropertyChangedSignal("Text"):Connect(function()
                                searchUpdateVersion = searchUpdateVersion + 1
                                local myVersion = searchUpdateVersion
                                task.delay(0.09, function()
                                    if myVersion ~= searchUpdateVersion then return end
                                    if not (open and panel and panel.Visible and searchBox and searchBox.Parent) then return end
                                    local q = normalizedSearchTerm()
                                    if q == lastAppliedSearch then return end
                                    lastAppliedSearch = q
                                    Dropdown._filtered = {}
                                    if q ~= "" then
                                        for _, v in ipairs(Dropdown._options) do
                                            if tostring(v):lower():find(q,1,true) then
                                                table.insert(Dropdown._filtered, v)
                                            end
                                        end
                                    end
                                    activeIndex = 1
                                    renderItems()
                                    if open and panel and panel.Parent and panel.Visible then
                                        local targetH = getTargetPanelHeight()
                                        positionPanel(targetH)
                                    end
                                    ensureVisible(activeIndex)
                                end)
                            end))
                        end

                        table.insert(conns, UserInputService.InputBegan:Connect(function(input)
                            if not panel.Visible or not open then return end
                            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                                local pos = getMouseGuiPosition(input)
                                local insideC = false
                                local insideP = false
                                local insideB = false

                                if input.UserInputType == Enum.UserInputType.Touch then
                                    local ok, guiAtPos = pcall(function()
                                        return SRV("GuiService"):GetGuiObjectsAtPosition(pos.X, pos.Y)
                                    end)
                                    if ok and type(guiAtPos) == "table" then
                                        for _, guiObj in ipairs(guiAtPos) do
                                            if guiObj and panel and guiObj:IsDescendantOf(panel) then insideP = true end
                                            if guiObj and trigger and guiObj:IsDescendantOf(trigger) then insideB = true end
                                            if guiObj and ctxMenu and ctxMenu.Parent and guiObj:IsDescendantOf(ctxMenu) then insideC = true end
                                        end
                                    end
                                end

                                if not insideP then
                                    local p = panel.AbsolutePosition; local ps = panel.AbsoluteSize
                                    insideP = pos.X >= p.X and pos.X <= p.X+ps.X and pos.Y >= p.Y and pos.Y <= p.Y+ps.Y
                                end
                                if not insideB then
                                    local b = trigger.AbsolutePosition; local bs = trigger.AbsoluteSize
                                    insideB = pos.X >= b.X and pos.X <= b.X+bs.X and pos.Y >= b.Y and pos.Y <= b.Y+bs.Y
                                end
                                if not insideC and ctxMenu and ctxMenu.Parent then
                                    local c = ctxMenu.AbsolutePosition; local cs = ctxMenu.AbsoluteSize
                                    insideC = pos.X >= c.X and pos.X <= c.X+cs.X and pos.Y >= c.Y and pos.Y <= c.Y+cs.Y
                                end
                                if not insideP and not insideB and not insideC then Dropdown:_closePanel() end
                            elseif input.KeyCode == Enum.KeyCode.Escape then
                                Dropdown:_closePanel()
                            elseif input.KeyCode == Enum.KeyCode.Up then
                                activeIndex = math.max(1, activeIndex - 1); ensureVisible(activeIndex)
                            elseif input.KeyCode == Enum.KeyCode.Down then
                                local n = #source(); activeIndex = math.min(n, activeIndex + 1); ensureVisible(activeIndex)
                            elseif input.KeyCode == Enum.KeyCode.Home then
                                activeIndex = 1; ensureVisible(activeIndex)
                            elseif input.KeyCode == Enum.KeyCode.End then
                                activeIndex = #source(); ensureVisible(activeIndex)
                            elseif input.KeyCode == Enum.KeyCode.Return or input.KeyCode == Enum.KeyCode.KeypadEnter then
                                local src = source(); if src[activeIndex] ~= nil then Dropdown:Set(src[activeIndex]) end
                            end
                        end))

                        
                        table.insert(conns, trigger:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
                            if open then positionPanel(panel.AbsoluteSize.Y) end
                        end))
                        table.insert(conns, root:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                            if open then positionPanel(panel.AbsoluteSize.Y) end
                        end))
                        
                        table.insert(conns, trigger:GetPropertyChangedSignal("Visible"):Connect(function()
                            if open and trigger.Visible == false then Dropdown:_closePanel() end
                        end))
                        table.insert(conns, trigger.AncestryChanged:Connect(function()
                            if open and not trigger:IsDescendantOf(root) then Dropdown:_closePanel() end
                        end))
                    end
                    function Dropdown:_closePanel()
                        if not open or anim then return end
                        open = false; anim = true
                        closeCtxMenu()
                        T(trigger,0.12,{BackgroundColor3 = Theme.Button}):Play()
                        local tStroke = trigger:FindFirstChild("Stroke")
                        if tStroke then T(tStroke,0.12,{Transparency = 0.45}):Play() end
                        T(caret,0.16,{TextColor3 = Theme.SubText}):Play(); caret.Text = "▼"
                        local tw = T(panel,0.18,{Size = UDim2.fromOffset(panel.AbsoluteSize.X, 0)})
                        tw:Play(); tw.Completed:Connect(function() panel.Visible = false; anim = false if type(Dropdown._onClose)=="function" then pcall(Dropdown._onClose) end end)
                        
                        task.delay(0.35, function()
                            if panel and panel.Parent and panel.Visible and panel.AbsoluteSize.Y <= 1 then
                                panel.Visible = false
                            end
                            anim = false
                        end)
                        disconnectAll()
                    end

                    trigger.MouseEnter:Connect(function()
                        if not open and not anim then
                            T(trigger,0.12,{BackgroundColor3 = Theme.Hover}):Play()
                            local s = trigger:FindFirstChild("Stroke"); if s then T(s,0.12,{Transparency = 0.35}):Play() end
                        end
                    end)
                    trigger.MouseLeave:Connect(function()
                        if not open and not anim then
                            T(trigger,0.12,{BackgroundColor3 = Theme.Button}):Play()
                            local s = trigger:FindFirstChild("Stroke"); if s then T(s,0.12,{Transparency = 0.45}):Play() end
                        end
                    end)
                    trigger.MouseButton1Click:Connect(function() if open then Dropdown:_closePanel() else openPanel() end end)
                    
                    trigger.MouseButton2Click:Connect(function(input)
                        if Dropdown._multi then openCtxMenu(input) end
                    end)

                    
                    function Dropdown:Open()
                        openPanel()
                    end
                    function Dropdown:Close()
                        self:_closePanel()
                    end
                    function Dropdown:Toggle()
                        if open then self:_closePanel() else openPanel() end
                    end

                    function Dropdown:Get()
                        if self._multi then
                            local list = {}
                            for _, opt in ipairs(self._options) do if self._values[tostring(opt)] then table.insert(list, opt) end end
                            return list
                        end
                        return self._value
                    end
                    local function resolveOption(v)
                        if table.find(Dropdown._options, v) then return v end
                        local sv = tostring(v)
                        for _, opt in ipairs(Dropdown._options) do if tostring(opt) == sv then return opt end end
                        return nil
                    end
                    function Dropdown:Set(v, silent)
                        if self._multi then
                            if v == nil then
                                self._values = {}
                            else
                                if type(v) == "table" then
                                    local newSet = {}
                                    for _, item in ipairs(v) do
                                        local r = resolveOption(item)
                                        if r ~= nil then newSet[tostring(r)] = true end
                                    end
                                    self._values = newSet
                                else
                                    local resolved = resolveOption(v); if not self._options or not resolved then return end
                                    local key = tostring(resolved)
                                    if self._values[key] then self._values[key] = nil else self._values[key] = true end
                                end
                            end
                            updateSelection(); refreshLabelFromSelection()
                            
                            if not silent and type(cb)=="function" then pcall(cb, self:Get()) end
                            return
                        end
                        
                        if v == nil then
                            self._value = nil
                            refreshLabelFromSelection()
                            if open then Dropdown:_closePanel() end
                            return
                        end
                        local resolved = resolveOption(v); if not self._options or not resolved then return end
                        self._value = resolved
                        refreshLabelFromSelection(); updateSelection();
                        if open then Dropdown:_closePanel() end
                        if not silent and type(cb)=="function" then pcall(cb, resolved) end
                    end
                    function Dropdown:SetOptions(nl)
                        self._options = {}
                        for _, val in ipairs(nl or {}) do table.insert(self._options, val) end
                        Dropdown._filtered = {}
                        if self._multi then
                            
                            local valid = {}
                            for _, opt in ipairs(self._options) do valid[tostring(opt)] = true end
                            for key, _ in pairs(self._values) do if not valid[key] then self._values[key] = nil end end
                        end
                        if panel.Visible then buildPanel(); renderItems(); updateSelection() end
                        refreshLabelFromSelection()
                    end
                    
                    function Dropdown:SelectAll(silent)
                        if not self._multi then return end
                        local newSet = {}
                        for _, opt in ipairs(self._options) do newSet[tostring(opt)] = true end
                        self._values = newSet
                        
                        
                        pcall(updateSelection)
                        pcall(refreshLabelFromSelection)
                        
                        
                        if panel and panel.Visible then
                            pcall(buildPanel)
                            pcall(renderItems)
                            pcall(updateSelection)
                        end
                        
                        if not silent and type(cb)=="function" then pcall(cb, self:Get()) end
                    end
                    function Dropdown:UnselectAll(silent)
                        if not self._multi then return end
                        self._values = {}
                        
                        
                        pcall(updateSelection)
                        pcall(refreshLabelFromSelection)
                        
                        
                        if panel and panel.Visible then
                            pcall(buildPanel)
                            pcall(renderItems)
                            pcall(updateSelection)
                        end
                        
                        if not silent and type(cb)=="function" then pcall(cb, self:Get()) end
                    end
                    function Dropdown:OnOpen(fn) self._onOpen = fn end
                    function Dropdown:OnClose(fn) self._onClose = fn end
                    function Dropdown:FocusSearch() if enableSearch and searchBox then pcall(function() searchBox:CaptureFocus() end) end end

                    Dropdown:SetOptions(options)
                    
                    if default ~= nil then
                        if isMulti then
                            if type(default) == "table" then Dropdown:Set(default, true) else Dropdown:Set({default}, true) end
                        else
                            Dropdown:Set(default, true)
                        end
                    end
                    refreshLabelFromSelection()
                    Dropdown._configNotify = function(self)
                        if type(cb) == "function" then cb(self:Get()) end
                    end
                    Library:_registerControl(Dropdown)
                    table.insert(Group._controls, Dropdown)
                    registerSearch(label)
                    return Dropdown
                end
                
                function Group:AddTextbox(o)
                    o = o or {}
                    local label = tostring(o.Name or "Text")
                    local placeholder = tostring(o.Placeholder or "")
                    local default = tostring(o.Default or "")
                    local cb = o.Callback
                    local id = o.Flag and tostring(o.Flag) or ("%s/%s/%s/%s/%s"):format(Window.Name, Category.Name, Page.Name, Group.Name, label)
                    local row = Create("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1,-2,0,30), Position = UDim2.fromOffset(0,nextY(30)), Parent = gFrame})
                    
                    Create("TextLabel", {BackgroundTransparency = 1, Size = UDim2.new(0.42,-6,1,0), Text = label, Font = Fonts.Medium, TextSize = 13, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, Parent = row})
                    local box = Create("TextBox", {BackgroundColor3 = Theme.Button, Size = UDim2.new(0.58,-4,1,0), Position = UDim2.new(0.42,4,0,0), ClearTextOnFocus = false, PlaceholderText = placeholder, Text = default, Font = Fonts.Regular, TextSize = 13, TextColor3 = Theme.Text, PlaceholderColor3 = Theme.SubText, TextTruncate = Enum.TextTruncate.AtEnd, ClipsDescendants = true, Parent = row}, {
                        Create("UICorner", {CornerRadius = UDim.new(0,3)}),
                        Create("UIStroke", {Name = "Stroke", Color = Theme.Stroke, Thickness = 1, Transparency = 0.55}),
                        Create("UIPadding", {PaddingLeft = UDim.new(0,6), PaddingRight = UDim.new(0,6)})
                    })
                    local focusBar = Create("Frame", {BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Size = UDim2.new(0,0,0,2), AnchorPoint = Vector2.new(0,1), Position = UDim2.new(0,0,1,0), BackgroundTransparency = 1, Parent = box})
                    local Textbox = { id = id, _value = default, _row = row, _skipConfig = o.SkipConfig == true }
                    function Textbox:Get() return box and box.Text or self._value end
                    function Textbox:Set(v, silent) v = tostring(v or "") self._value = v box.Text = v if not silent and type(cb)=="function" then pcall(cb,v) end end
                    
                    local _clearedOnce = false
                    box.Focused:Connect(function()
                        if not _clearedOnce and (box.Text == tostring(default or "")) then
                            box.Text = ""
                            _clearedOnce = true
                        end
                        focusBar.BackgroundTransparency = 0
                        focusBar.Size = UDim2.new(0,0,0,2)
                        T(focusBar,0.20,{Size = UDim2.new(1,0,0,2)}):Play()
                        T(box.Stroke,0.15,{Transparency = 0.35}):Play()
                    end)
                    box.FocusLost:Connect(function()
                        Textbox:Set(box.Text)
                        local tw1 = T(focusBar,0.18,{Size = UDim2.new(0,0,0,2)})
                        tw1:Play()
                        tw1.Completed:Connect(function() focusBar.BackgroundTransparency = 1 end)
                        T(box.Stroke,0.18,{Transparency = 0.55}):Play()
                    end)
                    Textbox._configNotify = function(self)
                        if type(cb) == "function" then cb(self:Get()) end
                    end
                    Library:_registerControl(Textbox)
                    table.insert(Group._controls, Textbox)
                    registerSearch(label)
                    return Textbox
                end
                
                function Group:AddParagraph(o)
                    o = o or {}
                    local label = tostring(o.Name or "Paragraph")
                    local text = tostring(o.Text or o.Value or "")
                    local cb = o.Callback 
                    local id = o.Flag and tostring(o.Flag) or ("%s/%s/%s/%s/%s"):format(Window.Name, Category.Name, Page.Name, Group.Name, label)
                    local h = tonumber(o.Height) or 48
                    local row = Create("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1,-2,0,h), Position = UDim2.fromOffset(0,nextY(h)), Parent = gFrame})
                    local box = Create("Frame", {BackgroundColor3 = Theme.Button, Size = UDim2.new(1,0,1,0), Parent = row}, {
                        Create("UICorner", {CornerRadius = UDim.new(0,4)}),
                        Create("UIStroke", {Name = "Stroke", Color = Theme.Stroke, Thickness = 1, Transparency = 0.45}),
                        Create("UIPadding", {PaddingLeft = UDim.new(0,10), PaddingRight = UDim.new(0,10), PaddingTop = UDim.new(0,8), PaddingBottom = UDim.new(0,8)})
                    })
                    local txt = Create("TextLabel", {BackgroundTransparency = 1, Size = UDim2.new(1,0,1,0), TextWrapped = true, Text = text, Font = Fonts.Regular, TextSize = 13, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Parent = box})
                    
                    local function measureNeededHeight(str)
                        local availW = math.max(20, row.AbsoluteSize.X - 20) 
                        local sz = TextService:GetTextSize(tostring(str or ""), 13, Fonts.Regular, Vector2.new(availW, math.huge))
                        local innerPadY = 8 + 8
                        local need = math.max(h, sz.Y + innerPadY)
                        return need
                    end
                    local function reflowToHeight(newH)
                        newH = math.floor(newH + 0.5)
                        local oldH = row.Size.Y.Offset
                        if newH == oldH then return end
                        local baseY = row.Position.Y.Offset
                        local delta = newH - oldH
                        row.Size = UDim2.new(row.Size.X.Scale, row.Size.X.Offset, 0, newH)
                        
                        for _, child in ipairs(gFrame:GetChildren()) do
                            if child ~= row and child:IsA("GuiObject") then
                                local pos = child.Position
                                if pos.Y.Scale == 0 and pos.X.Scale == 0 and pos.Y.Offset > baseY then
                                    child.Position = UDim2.new(pos.X.Scale, pos.X.Offset, pos.Y.Scale, pos.Y.Offset + delta)
                                end
                            end
                        end
                        
                        y = y + delta
                    end
                    local _resizeQueued = false
                    local _resizingActive = false
                    local function resizeNow()
                        if _resizingActive then return end
                        if row.AbsoluteSize.X <= 0 then
                            if not _resizeQueued then
                                _resizeQueued = true
                                task.delay(0.05, function()
                                    _resizeQueued = false
                                    resizeNow()
                                end)
                            end
                            return
                        end
                        _resizingActive = true
                        local need = measureNeededHeight(txt.Text)
                        reflowToHeight(need)
                        _resizingActive = false
                    end
                    
                    box.MouseEnter:Connect(function()
                        T(box,0.12,{BackgroundColor3 = Theme.Hover}):Play()
                        local s = box:FindFirstChild("Stroke"); if s then T(s,0.12,{Transparency = 0.25}):Play() end
                    end)
                    box.MouseLeave:Connect(function()
                        T(box,0.12,{BackgroundColor3 = Theme.Button}):Play()
                        local s = box:FindFirstChild("Stroke"); if s then T(s,0.12,{Transparency = 0.45}):Play() end
                    end)
                    local Paragraph = { id = id, _value = text, _label = label, _row = row, _box = box, _text = txt }
                    function Paragraph:Get() return self._value end
                    function Paragraph:Set(v, silent)
                        v = tostring(v or "")
                        self._value = v
                        txt.Text = v
                        resizeNow()
                        if not silent and type(cb) == "function" then pcall(cb, v) end
                    end
                    
                    row:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                        resizeNow()
                    end)
                    gFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                        resizeNow()
                    end)
                    
                    task.defer(resizeNow)
                    Library:_registerControl(Paragraph)
                    table.insert(Group._controls, Paragraph)
                    registerSearch(label)
                    return Paragraph
                end
                
                function Group:AddKeybind(o)
                    o = o or {}
                    local label = tostring(o.Name or "Keybind")
                    local default = o.Default
                    if typeof(default) ~= "EnumItem" and type(default) == "string" then
                        default = ParseKeyFromString(default) or default
                    end
                    local cb = o.Callback
                    local id = o.Flag and tostring(o.Flag) or ("%s/%s/%s/%s/%s"):format(Window.Name, Category.Name, Page.Name, Group.Name, label)
                    
                    
                    local mouseButtonNames = {
                        [Enum.UserInputType.MouseButton1] = "Mouse1",
                        [Enum.UserInputType.MouseButton2] = "Mouse2"
                    }
                    local row = Create("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1,0,0,30), Position = UDim2.fromOffset(0,nextY(30)), Parent = gFrame})
                    Create("TextLabel", {BackgroundTransparency = 1, Size = UDim2.new(0.5,-8,1,0), Text = label, Font = Fonts.Medium, TextSize = 13, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, Parent = row})
                    local initText
                    if default and typeof(default) == "EnumItem" then
                        initText = Library.FormatKeyName(default)
                    elseif type(default) == "string" then
                        initText = Library.FormatKeyName(default)
                    else
                        initText = "..."
                    end
                    local box = Create("TextButton", {BackgroundColor3 = Theme.Button, AutoButtonColor = false, Size = UDim2.new(0.5,-4,1,0), Position = UDim2.new(0.5,4,0,0), Text = initText, Font = Fonts.Regular, TextSize = 13, TextColor3 = Theme.SubText, Parent = row}, {Create("UICorner", {CornerRadius = UDim.new(0,4)}), Create("UIStroke", {Name = "Stroke", Color = Theme.Stroke, Thickness = 1, Transparency = 0.3})})
                    
                    local focusBar = Create("Frame", {BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Size = UDim2.new(0,0,0,2), AnchorPoint = Vector2.new(0,1), Position = UDim2.new(0,0,1,0), BackgroundTransparency = 1, Parent = box})
                    local stroke = box:FindFirstChild("Stroke")
                    local waiting = false
                    local actionName = sanitize(libraryName) .. "KeybindCapture_" .. id
                    

                    function startVisual()
                        
                        if focusBar then
                            focusBar.BackgroundTransparency = 0
                            focusBar.Size = UDim2.new(0,0,0,2)
                            T(focusBar,0.20,{Size = UDim2.new(1,0,0,2)}):Play()
                        end
                        if stroke then T(stroke,0.15,{Transparency = 0.18}):Play() end
                    end

                    function stopVisual()
                        
                        if focusBar then
                            local tw1 = T(focusBar,0.18,{Size = UDim2.new(0,0,0,2)})
                            tw1:Play()
                            tw1.Completed:Connect(function()
                                if focusBar.Parent then focusBar.BackgroundTransparency = 1 end
                            end)
                        end
                        if stroke then T(stroke,0.18,{Transparency = 0.3}):Play() end
                    end

                    local Keybind = { id = id, _value = default }
                    function Keybind:Get() return self._value end
                    function Keybind:Set(keycode, silent)
                        
                        if type(keycode) == "string" then
                            local parsed = ParseKeyFromString(keycode)
                            keycode = parsed or keycode
                        end

                        
                        if type(keycode) == "table" then
                            
                            local list = {}
                            for _, v in ipairs(keycode) do
                                if type(v) == "string" then
                                    local p = ParseKeyFromString(v)
                                    if p then v = p end
                                end
                                table.insert(list, v)
                            end
                            
                            if #list > 2 then list = { list[1], list[2] } end
                            self._value = list
                            
                            local parts = {}
                            for _, v in ipairs(list) do
                                table.insert(parts, Library.FormatKeyName(v))
                            end
                            box.Text = (#parts > 0) and table.concat(parts, " + ") or "..."
                        else
                            self._value = keycode
                            
                            if keycode then
                                box.Text = Library.FormatKeyName(keycode)
                            else
                                box.Text = "..."
                            end
                        end

                        box.TextColor3 = self._value and Theme.Text or Theme.SubText
                        box.Font = Fonts.Regular
                        pcall(function() box:SetAttribute("DendriteFontRole", "Regular") end)
                        
                        
                        box.Size = UDim2.new(0.5, -4, 1, 0)
                        
                        
                        if self._keybindId then
                            local keyName
                            if type(self._value) == "table" then
                                local parts = {}
                                for _, v in ipairs(self._value) do
                                    table.insert(parts, (v and (v.Name or mouseButtonNames[v])) or tostring(v))
                                end
                                
                                keyName = table.concat(parts, " + ")
                            else
                                keyName = self._value and (self._value.Name or mouseButtonNames[self._value]) or (type(self._value)=="string" and self._value or "None")
                            end
                            Library:_updateKeybind(self._keybindId, { key = keyName })
                        end
                    end

                    local function unbindSink()
                        pcall(function() ContextActionService:UnbindAction(actionName) end)
                    end

                    local function bindSink()
                        local capture = {}
                        local captureVersion = 0
                        local function finalize()
                            waiting = false
                            
                            local seen = {}
                            local out = {}
                            for _, v in ipairs(capture) do
                                local keyStr = tostring(v)
                                if not seen[keyStr] then seen[keyStr] = true; table.insert(out, v) end
                            end
                            
                            if #out > 2 then
                                local tmp = { out[1], out[2] }
                                out = tmp
                            end
                            if #out == 0 then
                                stopVisual(); unbindSink(); return
                            end
                            if #out == 1 then
                                Keybind:Set(out[1])
                            else
                                Keybind:Set(out)
                            end
                            stopVisual()
                            unbindSink()
                        end

                        local function handler(_, state, input)
                            if not waiting then return Enum.ContextActionResult.Pass end
                            if state ~= Enum.UserInputState.Begin then return Enum.ContextActionResult.Sink end
                            if input.UserInputType == Enum.UserInputType.Keyboard then
                                table.insert(capture, input.KeyCode)
                                captureVersion = captureVersion + 1
                                local myVer = captureVersion
                                
                                task.delay(0.22, function()
                                    if myVer == captureVersion and waiting then finalize() end
                                end)
                            elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
                                table.insert(capture, input.UserInputType)
                                finalize()
                            elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
                                
                                task.wait(0.1)
                                if waiting then
                                    table.insert(capture, input.UserInputType)
                                    finalize()
                                end
                            end
                            return Enum.ContextActionResult.Sink
                        end
                        
                        local keys = Enum.KeyCode:GetEnumItems()
                        ContextActionService:BindAction(actionName, handler, false, table.unpack(keys))
                    end

                    box.MouseButton1Click:Connect(function()
                        waiting = true
                        box.Text = "..."
                        box.Font = Fonts.Regular
                        pcall(function() box:SetAttribute("DendriteFontRole", "Regular") end)
                        box.TextColor3 = Theme.Text
                        startVisual()
                        bindSink()
                    end)

                    
                    do
                        local capture = {}
                        local captureVersion = 0
                        Library:_connect(UserInputService.InputBegan, function(input)
                            if not waiting then return end
                            if input.UserInputType == Enum.UserInputType.Keyboard then
                                table.insert(capture, input.KeyCode)
                                captureVersion = captureVersion + 1
                                local myVer = captureVersion
                                task.delay(0.22, function()
                                    if myVer == captureVersion and waiting then
                                        waiting = false
                                        
                                        local seen = {}
                                        local out = {}
                                        for _, v in ipairs(capture) do
                                            local s = tostring(v)
                                            if not seen[s] then seen[s] = true; table.insert(out, v) end
                                        end
                                        
                                        if #out > 2 then out = { out[1], out[2] } end
                                        if #out == 0 then stopVisual(); unbindSink(); capture = {}; return end
                                        if #out == 1 then Keybind:Set(out[1]) else Keybind:Set(out) end
                                        stopVisual()
                                        unbindSink()
                                        capture = {}
                                    end
                                end)
                            elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
                                waiting = false
                                Keybind:Set(input.UserInputType)
                                stopVisual()
                                unbindSink()
                            elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
                                task.wait(0.1)
                                if waiting then
                                    waiting = false
                                    Keybind:Set(input.UserInputType)
                                    stopVisual()
                                    unbindSink()
                                end
                            elseif input.KeyCode == Enum.KeyCode.Escape then
                                
                                waiting = false
                                stopVisual()
                                unbindSink()
                                if Keybind._value then
                                    box.Text = Library.FormatKeyName(Keybind._value)
                                else
                                    box.Text = "..."
                                end
                                box.TextColor3 = Keybind._value and Theme.Text or Theme.SubText
                                box.Font = Fonts.Regular
                                pcall(function() box:SetAttribute("DendriteFontRole", "Regular") end)
                            end
                        end)
                    end

                    
                    local function normalizeKeybindMode(m)
                        if type(m) ~= "string" then return nil end
                        m = m:lower()
                        if m == "hold" then return "Hold" end
                        if m == "toggle" then return "Toggle" end
                        if m == "always" then return "Always" end
                        return nil
                    end

                    local keybindMode = normalizeKeybindMode(o.Mode or o.KeybindMode) or "Hold" 
                    local keybindCtxMenu, keybindCtxOpen
                    local keybindCtxBlocker = nil
                    local keybindCtxConns = {}
                    local function keybindCtxDisconnectAll()
                        for i=#keybindCtxConns,1,-1 do keybindCtxConns[i]:Disconnect(); table.remove(keybindCtxConns,i) end
                    end
                    local function closeKeybindCtx()
                        if not keybindCtxOpen or not keybindCtxMenu then return end
                        keybindCtxOpen = false
                        keybindCtxDisconnectAll()
                        if keybindCtxBlocker and keybindCtxBlocker.Parent then pcall(function() keybindCtxBlocker:Destroy() end) end
                        keybindCtxBlocker = nil
                        pcall(function() if keybindCtxMenu then keybindCtxMenu:Destroy() end end)
                        keybindCtxMenu = nil
                        if Library._openKeybindCtxClose == closeKeybindCtx then Library._openKeybindCtxClose = nil end
                    end
                    box.MouseButton2Click:Connect(function()
                        if waiting then return end  
                        if Library._openKeybindCtxClose and Library._openKeybindCtxClose ~= closeKeybindCtx then pcall(Library._openKeybindCtxClose) end
                        closeKeybindCtx()
                        if keybindCtxMenu then pcall(function() keybindCtxMenu:Destroy() end); keybindCtxMenu=nil end

                        if Keybind and Keybind._mode then
                            keybindMode = Keybind._mode
                        end
                        
                        local menuZBase = 12000
                        keybindCtxBlocker = Create("TextButton", {AutoButtonColor = false, Modal = false, BackgroundTransparency = 1, Text = "", Size = UDim2.fromScale(1,1), Position = UDim2.fromOffset(0,0), ZIndex = menuZBase, Parent = RootGui})
                        table.insert(keybindCtxConns, keybindCtxBlocker.MouseButton1Click:Connect(function() closeKeybindCtx() end))
                        table.insert(keybindCtxConns, keybindCtxBlocker.MouseButton2Click:Connect(function() closeKeybindCtx() end))
                        table.insert(keybindCtxConns, keybindCtxBlocker.TouchTap:Connect(function() closeKeybindCtx() end))
                        
                        local textService = SRV("TextService")
                        local labelFont = Fonts.Medium
                        local labelSize = 11
                        local sidePad, vPad, gap, itemH = 10, 6, 2, 24
                        local function measure(text)
                            local sz = textService:GetTextSize(text or "", labelSize, labelFont, Vector2.new(1000, itemH))
                            return sz.X
                        end
                        
                        local keybindListText1 = measure("Add To List")
                        local keybindListText2 = measure("Remove From List")
                        local maxTextW = math.max(
                            measure("Hold"), 
                            measure("Toggle"), 
                            measure("Always"),
                            keybindListText1,
                            keybindListText2
                        )
                        local menuW = math.clamp(math.floor(maxTextW + (sidePad*2) + 16), 120, 200)
                        
                        keybindCtxMenu = Create("Frame", {BackgroundColor3 = Theme.Bg, BackgroundTransparency = 0, BorderSizePixel = 0, Size = UDim2.fromOffset(menuW,0), ZIndex = menuZBase + 1, ClipsDescendants = true, Parent = RootGui}, {
                            Create("UICorner", {CornerRadius = UDim.new(0,6)}),
                            Create("UIStroke", {Color = Theme.Stroke, Thickness = 1, Transparency = 0.40})
                        })
                        local shadow = Create("ImageLabel", {BackgroundTransparency = 1, Image = "rbxassetid://4996891970", ImageColor3 = Theme.Bg, ImageTransparency = 0.92, Size = UDim2.fromScale(1,1), ZIndex = (keybindCtxMenu.ZIndex or 1)-1, Parent = keybindCtxMenu})
                        shadow.ScaleType = Enum.ScaleType.Slice; shadow.SliceCenter = Rect.new(20,20,280,280)
                        
                        local content = Create("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, -(sidePad*2), 1, -(vPad*2)), Position = UDim2.fromOffset(sidePad, vPad), ZIndex = keybindCtxMenu.ZIndex + 1, Parent = keybindCtxMenu}, {
                            Create("UIListLayout", {Padding = UDim.new(0,gap), SortOrder = Enum.SortOrder.LayoutOrder})
                        })
                        
                        local function createModeItem(modeText, isSelected)
                            local btn = Create("TextButton", {AutoButtonColor = false, BackgroundTransparency = 0, BackgroundColor3 = Theme.Bg, Size = UDim2.new(1,0,0,itemH), Text = "", ZIndex = content.ZIndex + 1, Parent = content}, {
                                Create("UICorner", {CornerRadius = UDim.new(0,4)}),
                                Create("UIPadding", {PaddingLeft = UDim.new(0,8), PaddingRight = UDim.new(0,8)})
                            })
                            local textLabel = Create("TextLabel", {BackgroundTransparency = 1, Size = UDim2.new(1,0,1,0), Position = UDim2.fromOffset(0,0), Text = modeText, Font = labelFont, TextSize = labelSize, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Theme.Text, Parent = btn})
                            local underline = Create("Frame", {BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Size = UDim2.new(0, isSelected and 1 or 0, 0, 1), AnchorPoint = Vector2.new(0,1), Position = UDim2.new(0,0,1,-1), Parent = btn})
                            if isSelected then T(underline, 0.2, {Size = UDim2.new(0.8, 0, 0, 1)}):Play() end
                            
                            btn.MouseEnter:Connect(function() T(btn,0.10,{BackgroundColor3 = Theme.Hover}):Play() end)
                            btn.MouseLeave:Connect(function() T(btn,0.10,{BackgroundColor3 = Theme.Bg}):Play() end)
                            btn.MouseButton1Click:Connect(function() 
                                keybindMode = modeText
                                
                                if Keybind and Keybind.SetMode then Keybind:SetMode(modeText) end
                                closeKeybindCtx() 
                            end)
                            return btn
                        end
                        
                        
                        local function createKeybindListToggle()
                            local isInList = Keybind._keybindId and Library._keybinds[Keybind._keybindId] and Library._keybinds[Keybind._keybindId].showInList
                            local toggleText = isInList and "Remove From List" or "Add To List"
                            
                            local btn = Create("TextButton", {AutoButtonColor = false, BackgroundTransparency = 0, BackgroundColor3 = Theme.Bg, Size = UDim2.new(1,0,0,itemH), Text = "", ZIndex = content.ZIndex + 1, Parent = content}, {
                                Create("UICorner", {CornerRadius = UDim.new(0,4)}),
                                Create("UIPadding", {PaddingLeft = UDim.new(0,8), PaddingRight = UDim.new(0,8)})
                            })
                            local textLabel = Create("TextLabel", {BackgroundTransparency = 1, Size = UDim2.new(1,0,1,0), Position = UDim2.fromOffset(0,0), Text = toggleText, Font = labelFont, TextSize = labelSize, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Theme.Text, Parent = btn})
                            
                            btn.MouseEnter:Connect(function() T(btn,0.10,{BackgroundColor3 = Theme.Hover}):Play() end)
                            btn.MouseLeave:Connect(function() T(btn,0.10,{BackgroundColor3 = Theme.Bg}):Play() end)
                            btn.MouseButton1Click:Connect(function() 
                                if Keybind._keybindId then
                                    Library:_toggleKeybindInList(Keybind._keybindId)
                                end
                                closeKeybindCtx() 
                            end)
                            return btn
                        end
                        
                        createKeybindListToggle()
                        
                        
                        local separator = Create("Frame", {BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 1), Parent = content})
                        
                        createModeItem("Hold", keybindMode == "Hold")
                        createModeItem("Toggle", keybindMode == "Toggle")
                        createModeItem("Always", keybindMode == "Always")
                        
                        local menuH = (itemH * 4) + (gap * 4) + (vPad * 2) + 1 
                        keybindCtxMenu.Size = UDim2.fromOffset(menuW, menuH)
                        
                        local btnAbs = box.AbsolutePosition
                        local btnSize = box.AbsoluteSize
                        local guiInset = SRV("GuiService"):GetGuiInset()
                        
                        local px = btnAbs.X
                        local py = btnAbs.Y - menuH - 6 + guiInset.Y
                        keybindCtxMenu.Position = UDim2.fromOffset(px, py)
                        
                        Library._openKeybindCtxClose = closeKeybindCtx
                        keybindCtxOpen = true
                    end)

                    
                    local function getDefaultKeyName(keycode)
                        if keycode and keycode.Name then
                            return keycode.Name
                        elseif keycode and mouseButtonNames[keycode] then
                            return mouseButtonNames[keycode]
                        elseif type(keycode) == "string" then
                            
                            local parsed = ParseKeyFromString(keycode)
                            return (parsed and parsed.Name) or keycode
                        else
                            return "None"
                        end
                    end
                    
                    local keybindId = Library:_addKeybind(label, getDefaultKeyName(default), "Keybind", {
                        active = false,
                        showInList = true, 
                        keybindObject = Keybind
                    })
                    Keybind._keybindId = keybindId
                    Keybind._excludeFromKeybindList = tostring(o.Flag or ""):lower() == "librarykeybind"
                        or label:lower():gsub("%s+", "") == "librarykeybind"
                    if Keybind._excludeFromKeybindList then
                        Library:_updateKeybind(keybindId, {showInList = false})
                    end
                    Keybind._isActive = false
                    Keybind._mode = keybindMode 
                    Keybind._toggleState = false 

                    function Keybind:IsDown()
                        return self._isActive == true
                    end

                    function Keybind:GetMode()
                        return self._mode
                    end

                    function Keybind:SetMode(newMode, silent)
                        if newMode ~= "Hold" and newMode ~= "Toggle" and newMode ~= "Always" then return end
                        self._mode = newMode
                        
                        local newActive
                        if newMode == "Always" then
                            newActive = true
                        elseif newMode == "Toggle" then
                            newActive = self._toggleState
                        else 
                            newActive = false
                        end
                        self._isActive = newActive and true or false
                        if self._keybindId then
                            Library:_updateKeybind(self._keybindId, { active = self._isActive })
                        end
                        if not silent and type(cb) == "function" then
                            pcall(cb, self._isActive, self._value, self)
                        end
                    end

                    Keybind:SetMode(Keybind._mode, true)
                    if Keybind._mode == "Always" and type(cb) == "function" then
                        pcall(cb, true, Keybind._value, Keybind)
                    end
                    
                    
                    local function comboMatchesOnBegin(value, input)
                        if not value then return false end
                        if typeof(value) == "EnumItem" then
                            if value.EnumType == Enum.KeyCode then
                                return input.KeyCode == value
                            elseif value.EnumType == Enum.UserInputType then
                                return input.UserInputType == value
                            end
                            return false
                        elseif type(value) == "table" then
                            
                            local matchedPart = false
                            for _, part in ipairs(value) do
                                if typeof(part) == "EnumItem" then
                                    if part.EnumType == Enum.KeyCode and input.KeyCode == part then matchedPart = true; break end
                                    if part.EnumType == Enum.UserInputType and input.UserInputType == part then matchedPart = true; break end
                                end
                            end
                            if not matchedPart then return false end
                            
                            for _, part in ipairs(value) do
                                if typeof(part) == "EnumItem" and part.EnumType == Enum.KeyCode then
                                    if not UserInputService:IsKeyDown(part) then
                                        return false
                                    end
                                end
                            end
                            return true
                        end
                        return false
                    end

                    local originalUserInputBegan = Library:_connect(UserInputService.InputBegan, function(input, gameProcessed)
                        if gameProcessed then return end
                        local matches = comboMatchesOnBegin(Keybind._value, input)
                        if matches then
                            if Keybind._mode == "Toggle" then
                                Keybind._toggleState = not (Keybind._toggleState == true)
                                Keybind._isActive = Keybind._toggleState
                                Library:_updateKeybind(keybindId, {active = Keybind._isActive})
                                if type(cb) == "function" then pcall(cb, Keybind._isActive, Keybind._value, Keybind) end
                            elseif Keybind._mode == "Always" then
                                Keybind._isActive = true
                                Library:_updateKeybind(keybindId, {active = true})
                                if type(cb) == "function" then pcall(cb, true, Keybind._value, Keybind) end
                            else 
                                Keybind._isActive = true
                                Library:_updateKeybind(keybindId, {active = true})
                                if type(cb) == "function" then pcall(cb, true, Keybind._value, Keybind) end
                            end
                        end
                    end)

                    local function comboContainsPart(value, input)
                        if not value then return false end
                        if typeof(value) == "EnumItem" then
                            if value.EnumType == Enum.KeyCode then
                                return input.KeyCode == value
                            elseif value.EnumType == Enum.UserInputType then
                                return input.UserInputType == value
                            end
                            return false
                        elseif type(value) == "table" then
                            for _, part in ipairs(value) do
                                if typeof(part) == "EnumItem" then
                                    if part.EnumType == Enum.KeyCode and input.KeyCode == part then return true end
                                    if part.EnumType == Enum.UserInputType and input.UserInputType == part then return true end
                                end
                            end
                        end
                        return false
                    end

                    local originalUserInputEnded = Library:_connect(UserInputService.InputEnded, function(input, gameProcessed)
                        local matches = comboContainsPart(Keybind._value, input)
                        if matches then
                            if Keybind._mode == "Hold" then
                                Keybind._isActive = false
                                Library:_updateKeybind(keybindId, {active = false})
                                if type(cb) == "function" then pcall(cb, false, Keybind._value, Keybind) end
                            else
                                
                            end
                        end
                    end)

                    function Keybind:Destroy()
                        if originalUserInputBegan then pcall(function() originalUserInputBegan:Disconnect() end) end
                        if originalUserInputEnded then pcall(function() originalUserInputEnded:Disconnect() end) end
                        self._isActive = false
                        self._toggleState = false
                        if self._keybindId then
                            pcall(function() Library:_removeKeybind(self._keybindId) end)
                        end
                    end
                    
                    Keybind._configNotify = function(self)
                        if type(cb) == "function" then cb(self:IsDown(), self:Get(), self) end
                    end
                    Library:_registerControl(Keybind)
                    table.insert(Group._controls, Keybind)
                    registerSearch(label)
                    return Keybind
                end
                
                function Group:AddDivider(o)
                    o = o or {}
                    local text = o.Text
                    if text == nil or tostring(text) == "" then text = nil end
                    local rowHeight = 28
                    local row = Create("Frame", {
                        BackgroundTransparency = 1,
                        Size = UDim2.new(1, -2, 0, rowHeight),
                        Position = UDim2.fromOffset(0, nextY(rowHeight)),
                        Parent = gFrame
                    })
                    if not text then
                        local line = Create("Frame", {
                            BackgroundColor3 = Theme.Accent,
                            BackgroundTransparency = 0.25,
                            BorderSizePixel = 0,
                            Size = UDim2.new(1, 0, 0, 2),
                            Position = UDim2.new(0, 0, 0.5, 0),
                            AnchorPoint = Vector2.new(0, 0.5),
                            Parent = row
                        })
                        Create("UICorner", {CornerRadius = UDim.new(1, 1), Parent = line})
                    else
                        local textFont = Fonts.Medium
                        local textSize = 13
                        local padding = 12
                        local textLabel = Create("TextLabel", {
                            BackgroundTransparency = 1,
                            Text = tostring(text),
                            Font = textFont,
                            TextSize = textSize,
                            TextColor3 = Theme.Text,
                            TextXAlignment = Enum.TextXAlignment.Center,
                            TextYAlignment = Enum.TextYAlignment.Center,
                            Size = UDim2.new(0, 0, 0, 18),
                            Position = UDim2.new(0.5, 0, 0.5, 0),
                            AnchorPoint = Vector2.new(0.5, 0.5),
                            Parent = row
                        })
                        local ts = SRV("TextService")
                        local textWidth = ts:GetTextSize(tostring(text), textSize, textFont, Vector2.new(1000, 18)).X
                        textLabel.Size = UDim2.new(0, textWidth + padding*2, 0, 18)
                        local leftLine = Create("Frame", {
                            BackgroundColor3 = Theme.Accent,
                            BackgroundTransparency = 0.25,
                            BorderSizePixel = 0,
                            Size = UDim2.new(0.5, -(textWidth/2 + padding), 0, 2),
                            Position = UDim2.new(0, 0, 0.5, 0),
                            AnchorPoint = Vector2.new(0, 0.5),
                            Parent = row
                        })
                        Create("UICorner", {CornerRadius = UDim.new(1, 1), Parent = leftLine})
                        local rightLine = Create("Frame", {
                            BackgroundColor3 = Theme.Accent,
                            BackgroundTransparency = 0.25,
                            BorderSizePixel = 0,
                            Size = UDim2.new(0.5, -(textWidth/2 + padding), 0, 2),
                            Position = UDim2.new(0.5, (textWidth/2 + padding), 0.5, 0),
                            AnchorPoint = Vector2.new(0, 0.5),
                            Parent = row
                        })
                        Create("UICorner", {CornerRadius = UDim.new(1, 1), Parent = rightLine})
                    end
                    local dividerCount = Group._dividerCount or 0
                    dividerCount = dividerCount + 1
                    Group._dividerCount = dividerCount
                    local id = o.Flag and tostring(o.Flag) or ("%s/%s/%s/%s/DIVIDER_%d"):format(Window.Name, Category.Name, Page.Name, Group.Name, dividerCount)
                    local Divider = { id = id, _row = row, _text = text }
                    function Divider:Get() return self._text end
                    function Divider:Set(v)
                        self._text = v
                    end
                    Library:_registerControl(Divider)
                    table.insert(Group._controls, Divider)
                    return Divider
                end
                function Group:AddColorpicker(o)
                    o = o or {}
                    local label = tostring(o.Name or "Color")
                    local cb = o.Callback
                    local amount = math.max(1, tonumber(o.Amount) or 1)
                    local doSync = not (o.Sync == false)
                    
                    local startRainbow = false
                    local id = o.Flag and tostring(o.Flag) or ("%s/%s/%s/%s/%s"):format(Window.Name, Category.Name, Page.Name, Group.Name, label)
                    
                    local function clamp01(x) if x < 0 then return 0 elseif x > 1 then return 1 else return x end end
                    local function toRGB255(c)
                        return math.floor(c.R*255+0.5), math.floor(c.G*255+0.5), math.floor(c.B*255+0.5)
                    end
                    local function rgbToHex(r,g,b)
                        return string.format("#%02X%02X%02X", math.clamp(r,0,255), math.clamp(g,0,255), math.clamp(b,0,255))
                    end
                    local function hexToRGB(hex)
                        hex = tostring(hex or ""):gsub("^#","")
                        if #hex == 6 then
                            local r = tonumber(hex:sub(1,2),16)
                            local g = tonumber(hex:sub(3,4),16)
                            local b = tonumber(hex:sub(5,6),16)
                            if r and g and b then return r,g,b end
                        end
                        return nil
                    end
                    local function parseRGBText(t)
                        
                        local r,g,b = t:match("%s*(%d+)%s*,%s*(%d+)%s*,%s*(%d+)%s*")
                        if r and g and b then return tonumber(r), tonumber(g), tonumber(b) end
                        return nil
                    end

                    
                    Library._rainbowBus = Library._rainbowBus or { listeners = {}, conn = nil }
                    
                    
                    Library._globalRGBSync = Library._globalRGBSync or { active = false, listeners = {}, leader = nil, color = nil, phase = nil, s = nil, v = nil }
                    Library._globalPulseSync = Library._globalPulseSync or { active = false, listeners = {}, leader = nil, color = nil, phase = nil, s = nil, baseV = nil }
                    Library._globalColorpickerModeSync = Library._globalColorpickerModeSync or { locked = false, listeners = {} }
                    local _modeSyncId = tostring(id .. "_mode_" .. math.random(1000000, 9999999))

                    local function broadcastColorpickerMode(mode, index)
                        if Library._restoringConfig then return end
                        if not doSync then return end
                        local bus = Library._globalColorpickerModeSync
                        if not bus or bus.locked then return end
                        bus.locked = true
                        for listenerId, fn in pairs(bus.listeners) do
                            if listenerId ~= _modeSyncId then
                                pcall(fn, mode, index, _modeSyncId)
                            end
                        end
                        bus.locked = false
                    end
                    
                    
                    local function rainbowStart()
                        if Library._rainbowBus.conn then return end
                        local RS = SRV("RunService")
                        local t0 = tick()
                        Library._rainbowBus.conn = RS.RenderStepped:Connect(function()
                            local now = tick()
                            local dt = (now - t0)
                            Library._rainbowBus.now = now
                            Library._rainbowBus.dt = dt
                            local t = dt * 0.08 
                            local h = t % 1
                            Library._rainbowBus.h = h 
                            for _, fn in ipairs(Library._rainbowBus.listeners) do
                                pcall(fn, h, dt, now)
                            end
                        end)
                    end
                    local function rainbowAdd(fn)
                        table.insert(Library._rainbowBus.listeners, fn)
                        rainbowStart()
                        return fn
                    end
                    local function rainbowRemove(fn)
                        for i=#Library._rainbowBus.listeners,1,-1 do
                            if Library._rainbowBus.listeners[i] == fn then table.remove(Library._rainbowBus.listeners,i) end
                        end
                        if #Library._rainbowBus.listeners == 0 and Library._rainbowBus.conn then
                            Library._rainbowBus.conn:Disconnect(); Library._rainbowBus.conn = nil
                        end
                    end

                    
                    local defaults = {}
                    local function colorFromAny(v)
                        if typeof(v) == "Color3" then return v end
                        if type(v) == "table" and v.r and v.g and v.b then return Color3.fromRGB(v.r, v.g, v.b) end
                        if type(v) == "string" then
                            local r,g,b = parseRGBText(v)
                            if r then return Color3.fromRGB(r,g,b) end
                            local hr,hg,hb = hexToRGB(v)
                            if hr then return Color3.fromRGB(hr,hg,hb) end
                        end
                        return Theme.Accent
                    end
                    
                    local init = (o.Default ~= nil) and o.Default or o.Value
                    if type(init) == "table" and amount > 1 then
                        for i=1, amount do defaults[i] = colorFromAny(init[i]) end
                    else
                        local c = colorFromAny(init)
                        for i=1, amount do defaults[i] = c end
                    end

                    
                    local rowH = 30
                    local row = Create("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1,-2,0,rowH), Position = UDim2.fromOffset(0,nextY(rowH)), Parent = gFrame})
                    Create("TextLabel", {BackgroundTransparency = 1, Size = UDim2.new(0.42,-6,1,0), Text = label, Font = Fonts.Medium, TextSize = 13, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, Parent = row})
                    local holder = Create("Frame", {BackgroundTransparency = 1, Size = UDim2.new(0.58,-4,1,0), Position = UDim2.new(0.42,4,0,0), Parent = row}, {
                        Create("UIPadding", {PaddingLeft = UDim.new(0,0), PaddingRight = UDim.new(0,0)})
                    })
                    local layout = Create("UIListLayout", {Parent = holder, FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0,6), HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Center})

                    
                    local slots = {}
                    for i=1, amount do
                        local btn = Create("TextButton", {AutoButtonColor = false, BackgroundColor3 = Theme.Button, Size = UDim2.fromOffset(26,26), Text = "", Parent = holder}, {
                            Create("UICorner", {CornerRadius = UDim.new(0,4)}),
                            Create("UIStroke", {Name = "Stroke", Color = Theme.Stroke, Thickness = 1, Transparency = 0.35})
                        })
                        local fill = Create("Frame", {BackgroundColor3 = defaults[i], Size = UDim2.new(1,-6,1,-6), Position = UDim2.fromOffset(3,3), Parent = btn}, {
                            Create("UICorner", {CornerRadius = UDim.new(0,3)})
                        })
                        btn.MouseEnter:Connect(function() T(btn,0.12,{BackgroundColor3 = Theme.Hover}):Play(); local s = btn:FindFirstChild("Stroke"); if s then T(s,0.12,{Transparency = 0.25}):Play() end end)
                        btn.MouseLeave:Connect(function() T(btn,0.12,{BackgroundColor3 = Theme.Button}):Play(); local s = btn:FindFirstChild("Stroke"); if s then T(s,0.12,{Transparency = 0.35}):Play() end end)
                        slots[i] = { btn = btn, fill = fill, color = defaults[i], hsv = { Color3.toHSV(defaults[i]) }, rainbow = startRainbow, rainbowHook = nil, pulse = false, pulseHook = nil, hueOffset = 0, pulseHueOffset = 0, panel = nil, panelOpen = false }
                    end

                    
                    local panel, open, anim = nil, false, false
                    local panelBlocker = nil
                    local activeIndex = 1
                    local openConns = {}
                    local function disconnectAll()
                        for i=#openConns,1,-1 do openConns[i]:Disconnect(); table.remove(openConns,i) end
                    end

                    
                    local function copyText(s)
                        if typeof(setclipboard) == "function" then pcall(setclipboard, s) end
                        Library._clipboardColor = s
                    end
                    local function pasteText()
                        if typeof(getclipboard) == "function" then local ok, v = pcall(getclipboard); if ok then return v end end
                        return Library._clipboardColor
                    end

                    
                    local ctxMenu, ctxOpen
                    local ctxBlocker = nil
                    local ctxConns = {}
                    local function ctxDisconnectAll()
                        for i=#ctxConns,1,-1 do ctxConns[i]:Disconnect(); table.remove(ctxConns,i) end
                    end
                    local function closeCtx()
                        if not ctxOpen or not ctxMenu then return end
                        ctxOpen = false
                        ctxDisconnectAll()
                        if ctxBlocker and ctxBlocker.Parent then pcall(function() ctxBlocker:Destroy() end) end
                        ctxBlocker = nil
                        
                        pcall(function() if ctxMenu then ctxMenu:Destroy() end end)
                        ctxMenu = nil
                        if Library._openColorCtxClose == closeCtx then Library._openColorCtxClose = nil end
                    end
                    local function openCtx(btnFor)
                        if Library._openColorCtxClose and Library._openColorCtxClose ~= closeCtx then pcall(Library._openColorCtxClose) end
                        closeCtx()
                        if ctxMenu then pcall(function() ctxMenu:Destroy() end); ctxMenu=nil end
                        
                        local menuZBase = 12000
                        ctxBlocker = Create("TextButton", {AutoButtonColor = false, Modal = false, BackgroundTransparency = 1, Text = "", Size = UDim2.fromScale(1,1), Position = UDim2.fromOffset(0,0), ZIndex = menuZBase, Parent = RootGui})
                        table.insert(ctxConns, ctxBlocker.MouseButton1Click:Connect(function() closeCtx() end))
                        table.insert(ctxConns, ctxBlocker.MouseButton2Click:Connect(function() closeCtx() end))
                        table.insert(ctxConns, ctxBlocker.TouchTap:Connect(function() closeCtx() end))
                        
                        local textService = SRV("TextService")
                        local labelFont = Fonts.Medium
                        local labelSize = 12
                        local sidePad, vPad, gap, itemH = 10, 6, 2, 24
                        local function measure(text)
                            local sz = textService:GetTextSize(text or "", labelSize, labelFont, Vector2.new(1000, itemH))
                            return sz.X
                        end
                        local maxTextW = math.max(measure("Copy Value"), measure("Paste Value"))
                        local menuW = math.clamp(math.floor(maxTextW + (sidePad*2) + 8), 140, 220)
                        ctxMenu = Create("Frame", {BackgroundColor3 = Theme.Bg, BackgroundTransparency = 0, BorderSizePixel = 0, Size = UDim2.fromOffset(menuW,0), ZIndex = menuZBase + 1, ClipsDescendants = true, Parent = RootGui}, {
                            Create("UICorner", {CornerRadius = UDim.new(0,6)}),
                            Create("UIStroke", {Color = Theme.Stroke, Thickness = 1, Transparency = 0.40})
                        })
                        local shadow2 = Create("ImageLabel", {BackgroundTransparency = 1, Image = "rbxassetid://4996891970", ImageColor3 = Theme.Bg, ImageTransparency = 0.92, Size = UDim2.fromScale(1,1), ZIndex = (ctxMenu.ZIndex or 1)-1, Parent = ctxMenu})
                        shadow2.ScaleType = Enum.ScaleType.Slice; shadow2.SliceCenter = Rect.new(20,20,280,280)
                        local content = Create("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, -(sidePad*2), 1, -(vPad*2)), Position = UDim2.fromOffset(sidePad, vPad), ZIndex = ctxMenu.ZIndex + 1, Parent = ctxMenu}, {
                            Create("UIListLayout", {Padding = UDim.new(0,gap), SortOrder = Enum.SortOrder.LayoutOrder})
                        })
                        local function item(text, on)
                            local btn = Create("TextButton", {AutoButtonColor = false, BackgroundTransparency = 0, BackgroundColor3 = Theme.Bg, Size = UDim2.new(1,0,0,itemH), Text = "", ZIndex = content.ZIndex + 1, Parent = content}, {
                                Create("UICorner", {CornerRadius = UDim.new(0,4)}),
                                Create("UIPadding", {PaddingLeft = UDim.new(0,8), PaddingRight = UDim.new(0,8)})
                            })
                            Create("TextLabel", {BackgroundTransparency = 1, Size = UDim2.new(1,0,1,0), Position = UDim2.fromOffset(0,0), Text = text, Font = labelFont, TextSize = labelSize, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Theme.Text, Parent = btn})
                            btn.MouseEnter:Connect(function() T(btn,0.10,{BackgroundColor3 = Theme.Hover}):Play() end)
                            btn.MouseLeave:Connect(function() T(btn,0.10,{BackgroundColor3 = Theme.Bg}):Play() end)
                            btn.MouseButton1Click:Connect(function() on(); closeCtx() end)
                            return btn
                        end
                        item("Copy Value", function()
                            local slot = slots[activeIndex]
                            local c = slot.color
                            local r,g,b = toRGB255(c)
                            
                            local modeInfo = ""
                            if slot.rainbow then modeInfo = "|RGB" end
                            if slot.pulse then modeInfo = "|PULSE" end
                            copyText(string.format("%d, %d, %d%s", r,g,b, modeInfo))
                        end)
                        item("Paste Value", function()
                            local txt = pasteText()
                            if not txt then return end
                            
                            local colorPart, modePart = txt:match("^([^|]+)|(.+)$")
                            if not modePart then
                                colorPart = txt
                                modePart = ""
                            end
                            local r,g,b = parseRGBText(colorPart)
                            if not r then 
                                local hr,hg,hb = hexToRGB(colorPart)
                                if hr then r,g,b = hr,hg,hb end 
                            end
                            if r then
                                local c = Color3.fromRGB(r,g,b)
                                local h,s,v = Color3.toHSV(c)
                                slots[activeIndex].hsv = {h,s,v}
                                slots[activeIndex].color = c
                                slots[activeIndex].fill.BackgroundColor3 = c
                                
                                
                                if modePart and modePart ~= "" then
                                    
                                    local currentColorpicker = nil
                                    for _, control in pairs(Library._controls) do
                                        if control.id == id and control._enableRainbow then
                                            currentColorpicker = control
                                            break
                                        end
                                    end
                                    
                                    if currentColorpicker then
                                        if modePart == "RGB" then
                                            currentColorpicker._enableRainbow(activeIndex)
                                        elseif modePart == "PULSE" then
                                            currentColorpicker._enablePulse(activeIndex)
                                        end
                                    end
                                end
                                
                                
                                if open and panel and panel.Visible then
                                    updateSVBackground(h)
                                    if svCursor and sv then svCursor.Position = UDim2.fromOffset(s*(sv.AbsoluteSize.X), (1-v)*(sv.AbsoluteSize.Y)) end
                                    if hueGrab and hueSlider then hueGrab.Position = UDim2.fromOffset(math.floor(hueSlider.AbsoluteSize.X/2), h*(hueSlider.AbsoluteSize.Y)) end
                                    if rgbBox and not rgbBox:IsFocused() then rgbBox.Text = string.format("%d, %d, %d", r,g,b) end
                                    if hexBox and not hexBox:IsFocused() then hexBox.Text = rgbToHex(r,g,b) end
                                end
                                
                                if type(cb)=="function" then pcall(cb, c, activeIndex) end
                            end
                        end)
                        
                        local finalH = vPad*2 + (itemH*2) + gap
                        local btnAbs = btnFor.AbsolutePosition
                        local btnSize = btnFor.AbsoluteSize
                        
                        local guiInset = SRV("GuiService"):GetGuiInset()
                        
                        local px = btnAbs.X
                        local py = btnAbs.Y - finalH - 6 + guiInset.Y
                        ctxMenu.Position = UDim2.fromOffset(px, py)
                        ctxMenu.Size = UDim2.fromOffset(menuW,0)
                        local tw = T(ctxMenu,0.14,{Size = UDim2.fromOffset(menuW, finalH), BackgroundTransparency = 0})
                        tw:Play(); ctxOpen = true
                        
                        Library._openColorCtxClose = closeCtx
                        
                        table.insert(ctxConns, ctxMenu.InputBegan:Connect(function() end))
                    end

                    
                    local sv, svWhite, svBlack, svCursor
                    local hueSlider, hueGrab
                    local rgbBox, hexBox
                    local rainbowToggle 
                    local function hsvToColor(hsv)
                        return Color3.fromHSV(clamp01(hsv[1] or 0), clamp01(hsv[2] or 0), clamp01(hsv[3] or 0))
                    end
                    local function updateSVBackground(h)
                        if sv then sv.BackgroundColor3 = Color3.fromHSV(h,1,1) end
                    end
                    local function applyColorFromHSV(index)
                        local slot = slots[index]
                        local hsv = slot.hsv
                        local c = hsvToColor(hsv)
                        slot.color = c
                        slot.fill.BackgroundColor3 = c
                        
                        if open and activeIndex == index then
                            if rgbBox and not rgbBox:IsFocused() then local r,g,b = toRGB255(c); rgbBox.Text = string.format("%d, %d, %d", r,g,b) end
                            if hexBox and not hexBox:IsFocused() then local r,g,b = toRGB255(c); hexBox.Text = rgbToHex(r,g,b) end
                        end
                        if type(cb)=="function" then pcall(cb, c, index) end
                    end

                    local function updateGlobalSyncFromSlot(slot)
                        if not doSync or not slot then return end
                        local h = (slot.hsv and slot.hsv[1]) or 0
                        local s = (slot.hsv and slot.hsv[2]) or 1
                        local v = (slot.hsv and slot.hsv[3]) or 1
                        local busH = (Library._rainbowBus and Library._rainbowBus.h)

                        if slot.rainbow and Library._globalRGBSync then
                            local bus = Library._globalRGBSync
                            if busH ~= nil then bus.phase = (h - busH) % 1 end
                            bus.s = s
                            bus.v = v
                        end
                        if slot.pulse and Library._globalPulseSync then
                            local bus = Library._globalPulseSync
                            if busH ~= nil then bus.phase = (h - busH) % 1 end
                            bus.s = s
                            bus.baseV = v
                        end
                    end
                    local function setHSV(index, h,s,v)
                        local slot = slots[index]
                        if not slot then return end
                        
                        
                        
                        
                        local H,S,V = slot.hsv[1], slot.hsv[2], slot.hsv[3]
                        if h~=nil then H=h end; if s~=nil then S=s end; if v~=nil then V=v end
                        slot.hsv = { clamp01(H), clamp01(S), clamp01(V) }
                        if slot.updateSVBackground then slot.updateSVBackground(H) end
                        applyColorFromHSV(index)
                        updateGlobalSyncFromSlot(slot)

                    end
                    
                    
                    local function setHSVDrag(index, h,s,v)
                        local slot = slots[index]
                        if not slot then return end
                        
                        local H,S,V = slot.hsv[1], slot.hsv[2], slot.hsv[3]
                        if h~=nil then H=h end; if s~=nil then S=s end; if v~=nil then V=v end
                        slot.hsv = { clamp01(H), clamp01(S), clamp01(V) }
                        if slot.updateSVBackground then slot.updateSVBackground(H) end
                        applyColorFromHSV(index)
                        updateGlobalSyncFromSlot(slot)
                    end

                    
                    local function attachRainbow(i)
                        local slot = slots[i]
                        
                        if Library._rainbowBus and Library._rainbowBus.h then
                            local currentH = slot.hsv[1] or 0
                            slot.hueOffset = (currentH - Library._rainbowBus.h) % 1
                        end
                        return rainbowAdd(function(h)
                            local bus = doSync and Library._globalRGBSync or nil
                            local phase = (bus and bus.phase) or (slot.hueOffset or 0)
                            local s0 = (bus and bus.s) or (slot.hsv[2] or 1)
                            local v0 = (bus and bus.v) or (slot.hsv[3] or 1)
                            
                            local s = math.max(0.8, s0)
                            local v = math.max(0.7, v0)
                            local hh = (h + phase) % 1
                            slot.hsv = {hh, s, v}
                            local c = luvRainbow(hh, s, v)
                            slot.color = c
                            slot.fill.BackgroundColor3 = c

                            if doSync and bus then
                                bus.color = c
                            end
                            
                            if open and activeIndex == i then
                                updateSVBackground(hh)
                                if hueSlider and hueGrab then hueGrab.Position = UDim2.fromOffset(math.floor(hueSlider.AbsoluteSize.X/2), hh * hueSlider.AbsoluteSize.Y) end
                                applyColorFromHSV(i)
                            else
                                
                                if type(cb) == "function" then pcall(cb, c, i) end
                            end
                        end)
                    end

                    
                    local cbMark, pulseMark
                    
                    
                    local function updateSVBackground(h)
                        if sv then sv.BackgroundColor3 = Color3.fromHSV(h,1,1) end
                    end
                    
                    local function setCheckbox(on)
                        if cbMark then cbMark.Visible = on and true or false end
                    end
                    
                    local function setPulseCheckbox(on)
                        if pulseMark then pulseMark.Visible = on and true or false end
                    end
                    
                    
                    local function updateSlotUI(i)
                        local slot = slots[i]
                        if open and activeIndex == i then
                            setCheckbox(slot.rainbow or false)
                            setPulseCheckbox(slot.pulse or false)
                        end
                    end
                    local function disableRainbow(i)
                        local slot = slots[i]
                        slot.rainbow = false
                        slot._resumeRainbow = nil
                        if slot.rainbowHook then rainbowRemove(slot.rainbowHook); slot.rainbowHook = nil end
                        
                        if doSync and slot._syncId then
                            local oldSyncId = slot._syncId
                            Library._globalRGBSync.listeners[slot._syncId] = nil
                            slot._syncId = nil

                            if Library._globalRGBSync.leader == oldSyncId then
                                Library._globalRGBSync.leader = nil
                                for k,_ in pairs(Library._globalRGBSync.listeners) do
                                    Library._globalRGBSync.leader = k
                                    break
                                end
                            end
                            
                            local hasActiveRGB = false
                            for _, listener in pairs(Library._globalRGBSync.listeners) do 
                                if listener then hasActiveRGB = true break end 
                            end
                            Library._globalRGBSync.active = hasActiveRGB
                            if not hasActiveRGB then
                                Library._globalRGBSync.leader = nil
                                Library._globalRGBSync.color = nil
                                Library._globalRGBSync.phase = nil
                                Library._globalRGBSync.s = nil
                                Library._globalRGBSync.v = nil
                            end
                        elseif not doSync then
                            slot._syncId = nil
                        end
                        updateSlotUI(i)
                        
                        if open and activeIndex == i then
                            local h,s,v = table.unpack(slot.hsv)
                            updateSVBackground(h)
                            if svCursor and sv then svCursor.Position = UDim2.fromOffset(s*(sv.AbsoluteSize.X), (1-v)*(sv.AbsoluteSize.Y)) end
                            if hueGrab and hueSlider then hueGrab.Position = UDim2.fromOffset(math.floor(hueSlider.AbsoluteSize.X/2), h*(hueSlider.AbsoluteSize.Y)) end
                        end
                        broadcastColorpickerMode("off", i)
                    end
                    local function enableRainbow(i)
                        local slot = slots[i]
                        
                        if slot.pulseHook then rainbowRemove(slot.pulseHook); slot.pulseHook = nil end
                        slot.pulse = false
                        slot._resumePulse = nil
                        
                        if doSync and slot._pulseSyncId then
                            local oldSyncId = slot._pulseSyncId
                            Library._globalPulseSync.listeners[slot._pulseSyncId] = nil
                            slot._pulseSyncId = nil
                            local hasActivePulse = false
                            for _, listener in pairs(Library._globalPulseSync.listeners) do 
                                if listener then hasActivePulse = true break end 
                            end
                            Library._globalPulseSync.active = hasActivePulse
                            if Library._globalPulseSync.leader == oldSyncId then
                                Library._globalPulseSync.leader = nil
                                for k,_ in pairs(Library._globalPulseSync.listeners) do
                                    Library._globalPulseSync.leader = k
                                    break
                                end
                            end
                            if not hasActivePulse then
                                Library._globalPulseSync.leader = nil
                                Library._globalPulseSync.color = nil
                            end
                        elseif not doSync then
                            slot._pulseSyncId = nil
                        end
                        
                        local syncId = nil
                        if doSync then
                            Library._globalRGBSync.active = true
                            syncId = tostring(id .. "_" .. i .. "_" .. math.random(1000000, 9999999))
                            slot._syncId = syncId

                            Library._globalRGBSync.listeners[syncId] = function(syncColor, sourceId)
                                if not slot.rainbow or sourceId == syncId then return end 
                                local h,s,v = Color3.toHSV(syncColor)
                                slot.hsv = {h,s,v}
                                if Library._rainbowBus and Library._rainbowBus.h then
                                    slot.hueOffset = (h - Library._rainbowBus.h) % 1
                                end
                                slot.color = syncColor
                                slot.fill.BackgroundColor3 = syncColor
                                if type(cb) == "function" then pcall(cb, syncColor, i) end
                                if open and activeIndex == i then
                                    updateSVBackground(h)
                                    if svCursor and sv then svCursor.Position = UDim2.fromOffset(s*(sv.AbsoluteSize.X), (1-v)*(sv.AbsoluteSize.Y)) end
                                    if hueGrab and hueSlider then hueGrab.Position = UDim2.fromOffset(math.floor(hueSlider.AbsoluteSize.X/2), h*(hueSlider.AbsoluteSize.Y)) end
                                    if rgbBox and not rgbBox:IsFocused() then local r,g,b = toRGB255(syncColor); rgbBox.Text = string.format("%d, %d, %d", r,g,b) end
                                    if hexBox and not hexBox:IsFocused() then local r,g,b = toRGB255(syncColor); hexBox.Text = rgbToHex(r,g,b) end
                                end
                            end
                        else
                            slot._syncId = nil
                        end

                        if doSync and Library._globalRGBSync then
                            local bus = Library._globalRGBSync
                            local busH = (Library._rainbowBus and Library._rainbowBus.h)
                            local hasExisting = false
                            for k, _ in pairs(bus.listeners or {}) do
                                if k ~= syncId then
                                    hasExisting = true
                                    break
                                end
                            end
                            
                            if hasExisting and bus.phase ~= nil then
                                slot.hueOffset = bus.phase
                                slot.hsv[2] = bus.s or slot.hsv[2]
                                slot.hsv[3] = bus.v or slot.hsv[3]
                                if busH ~= nil then
                                    slot.hsv[1] = (busH + bus.phase) % 1
                                end
                            else
                                if bus.phase == nil and busH ~= nil then
                                    bus.phase = ((slot.hsv[1] or 0) - busH) % 1
                                elseif bus.phase == nil then
                                    bus.phase = 0
                                end
                                if bus.s == nil then bus.s = slot.hsv[2] or 1 end
                                if bus.v == nil then bus.v = slot.hsv[3] or 1 end
                                slot.hueOffset = bus.phase
                                slot.hsv[2] = bus.s
                                slot.hsv[3] = bus.v
                                if busH ~= nil then
                                    slot.hsv[1] = (busH + bus.phase) % 1
                                end
                            end
                        end
                        if slot.rainbowHook then rainbowRemove(slot.rainbowHook); slot.rainbowHook = nil end
                        slot.rainbow = true
                        slot.rainbowHook = attachRainbow(i)
                        if doSync and Library._globalRGBSync and Library._rainbowBus and Library._rainbowBus.h then
                            local bus = Library._globalRGBSync
                            local hh = ((Library._rainbowBus.h or 0) + (bus.phase or 0)) % 1
                            local s = math.max(0.8, bus.s or slot.hsv[2] or 1)
                            local v = math.max(0.7, bus.v or slot.hsv[3] or 1)
                            local c0 = luvRainbow(hh, s, v)
                            slot.color = c0
                            slot.fill.BackgroundColor3 = c0
                            bus.color = c0
                            if type(cb) == "function" then pcall(cb, c0, i) end
                        end
                        updateSlotUI(i)
                        
                        task.defer(function()
                            if open and activeIndex == i then
                                setCheckbox(slot.rainbow or false)
                            end
                        end)
                        broadcastColorpickerMode("rgb", i)
                    end
                    local function disablePulse(i)
                        local slot = slots[i]
                        slot.pulse = false
                        slot._resumePulse = nil
                        if slot.pulseHook then rainbowRemove(slot.pulseHook); slot.pulseHook = nil end
                        
                        if doSync and slot._pulseSyncId then
                            local oldSyncId = slot._pulseSyncId
                            Library._globalPulseSync.listeners[slot._pulseSyncId] = nil
                            slot._pulseSyncId = nil

                            if Library._globalPulseSync.leader == oldSyncId then
                                Library._globalPulseSync.leader = nil
                                for k,_ in pairs(Library._globalPulseSync.listeners) do
                                    Library._globalPulseSync.leader = k
                                    break
                                end
                            end
                            
                            local hasActivePulse = false
                            for _, listener in pairs(Library._globalPulseSync.listeners) do 
                                if listener then hasActivePulse = true break end 
                            end
                            Library._globalPulseSync.active = hasActivePulse
                            if not hasActivePulse then
                                Library._globalPulseSync.leader = nil
                                Library._globalPulseSync.color = nil
                                Library._globalPulseSync.phase = nil
                                Library._globalPulseSync.s = nil
                                Library._globalPulseSync.baseV = nil
                            end
                        elseif not doSync then
                            slot._pulseSyncId = nil
                        end
                        updateSlotUI(i)
                        broadcastColorpickerMode("off", i)
                    end
                    local function enablePulse(i)
                        local slot = slots[i]
                        
                        if slot.rainbowHook then rainbowRemove(slot.rainbowHook); slot.rainbowHook = nil end
                        slot.rainbow = false
                        slot._resumeRainbow = nil
                        
                        if doSync and slot._syncId then
                            local oldSyncId = slot._syncId
                            Library._globalRGBSync.listeners[slot._syncId] = nil
                            slot._syncId = nil
                            local hasActiveRGB = false
                            for _, listener in pairs(Library._globalRGBSync.listeners) do 
                                if listener then hasActiveRGB = true break end 
                            end
                            Library._globalRGBSync.active = hasActiveRGB
                            if Library._globalRGBSync.leader == oldSyncId then
                                Library._globalRGBSync.leader = nil
                                for k,_ in pairs(Library._globalRGBSync.listeners) do
                                    Library._globalRGBSync.leader = k
                                    break
                                end
                            end
                            if not hasActiveRGB then
                                Library._globalRGBSync.leader = nil
                                Library._globalRGBSync.color = nil
                            end
                        elseif not doSync then
                            slot._syncId = nil
                        end
                        
                        local syncId = nil
                        if doSync then
                            Library._globalPulseSync.active = true
                            syncId = tostring(id .. "_" .. i .. "_" .. math.random(1000000, 9999999))
                            slot._pulseSyncId = syncId

                            Library._globalPulseSync.listeners[syncId] = function(syncColor, sourceId)
                                if not slot.pulse or sourceId == syncId then return end 
                                slot.color = syncColor
                                slot.fill.BackgroundColor3 = syncColor
                                if type(cb) == "function" then pcall(cb, syncColor, i) end
                                if open and activeIndex == i then
                                    if rgbBox and not rgbBox:IsFocused() then local r,g,b = toRGB255(syncColor); rgbBox.Text = string.format("%d, %d, %d", r,g,b) end
                                    if hexBox and not hexBox:IsFocused() then local r,g,b = toRGB255(syncColor); hexBox.Text = rgbToHex(r,g,b) end
                                end
                            end
                        else
                            slot._pulseSyncId = nil
                        end

                        if doSync and Library._globalPulseSync then
                            local bus = Library._globalPulseSync
                            local busH = (Library._rainbowBus and Library._rainbowBus.h)
                            local hasExisting = false
                            for k, _ in pairs(bus.listeners or {}) do
                                if k ~= syncId then
                                    hasExisting = true
                                    break
                                end
                            end
                            if hasExisting and bus.phase ~= nil then
                                slot.pulseHueOffset = bus.phase
                                slot.hsv[2] = bus.s or slot.hsv[2]
                                slot.hsv[3] = bus.baseV or slot.hsv[3]
                                if busH ~= nil then
                                    slot.hsv[1] = (busH + bus.phase) % 1
                                end
                            else
                                if bus.phase == nil and busH ~= nil then
                                    bus.phase = ((slot.hsv[1] or 0) - busH) % 1
                                elseif bus.phase == nil then
                                    bus.phase = 0
                                end
                                if bus.s == nil then bus.s = slot.hsv[2] or 1 end
                                if bus.baseV == nil then bus.baseV = slot.hsv[3] or 1 end
                                slot.pulseHueOffset = bus.phase
                                slot.hsv[2] = bus.s
                                slot.hsv[3] = bus.baseV
                                if busH ~= nil then
                                    slot.hsv[1] = (busH + bus.phase) % 1
                                end
                            end
                        end
                        
                        if Library._rainbowBus and Library._rainbowBus.h then
                            local currentH = slot.hsv[1] or 0
                            slot.pulseHueOffset = (currentH - Library._rainbowBus.h) % 1
                        else
                            
                            slot.pulseHueOffset = 0
                        end
                        if slot.pulseHook then rainbowRemove(slot.pulseHook); slot.pulseHook = nil end
                        slot.pulse = true
                        
                        slot.pulseHook = rainbowAdd(function(h)
                            local bus = doSync and Library._globalPulseSync or nil
                            local phase = (bus and bus.phase) or (slot.pulseHueOffset or 0)
                            local s0 = (bus and bus.s) or (slot.hsv[2] or 1)
                            local baseV0 = (bus and bus.baseV) or (slot.hsv[3] or 1)
                            
                            local s = math.max(0.8, s0)
                            local baseV = math.max(0.7, baseV0)
                            local hh = (h + phase) % 1
                            local dt = (Library._rainbowBus and Library._rainbowBus.dt) or tick()
                            local pulseT = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(dt * 4))
                            local c = luvPulse(hh, s, baseV, pulseT)
                            slot.hsv = {hh, s, baseV}
                            slot.color = c
                            slot.fill.BackgroundColor3 = c

                            if doSync and bus then
                                bus.color = c
                            end
                            if type(cb) == "function" then pcall(cb, c, i) end
                            if open and activeIndex == i then
                                if rgbBox and not rgbBox:IsFocused() then local r,g,b = toRGB255(c); rgbBox.Text = string.format("%d, %d, %d", r,g,b) end
                                if hexBox and not hexBox:IsFocused() then local r,g,b = toRGB255(c); hexBox.Text = rgbToHex(r,g,b) end
                            end
                        end)
                        if doSync and Library._globalPulseSync and Library._rainbowBus and Library._rainbowBus.h then
                            local bus = Library._globalPulseSync
                            local hh = ((Library._rainbowBus.h or 0) + (bus.phase or 0)) % 1
                            local s = math.max(0.8, bus.s or slot.hsv[2] or 1)
                            local baseV = math.max(0.7, bus.baseV or slot.hsv[3] or 1)
                            local dt = (Library._rainbowBus and Library._rainbowBus.dt) or tick()
                            local pulseT = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(dt * 4))
                            local c0 = luvPulse(hh, s, baseV, pulseT)
                            slot.color = c0
                            slot.fill.BackgroundColor3 = c0
                            bus.color = c0
                            if type(cb) == "function" then pcall(cb, c0, i) end
                        end
                        updateSlotUI(i)
                        
                        task.defer(function()
                            if open and activeIndex == i then
                                setPulseCheckbox(slot.pulse or false)
                            end
                        end)
                        broadcastColorpickerMode("pulse", i)
                    end
                    function resolveColorPanelPosition(targetBtn, width, height)
                        width = math.max(0, width or 250)
                        height = math.max(0, height or 220)
                        local btnAbs = targetBtn.AbsolutePosition
                        local btnSize = targetBtn.AbsoluteSize
                        
                        local guiInset = SRV("GuiService"):GetGuiInset()
                        
                        local px = btnAbs.X
                        local py = btnAbs.Y + btnSize.Y + 6 + guiInset.Y
                        return px, py
                    end

                    local function openPanel(btnFor, index)
                        if anim then return end
                        
                        if open and panel and activeIndex == index then
                            if Library._openColorPanelClose then pcall(Library._openColorPanelClose); Library._openColorPanelClose = nil end
                            return
                        end
                        if open and panel then
                            
                            activeIndex = index
                            
                            
                            local targetPanel = slots[index] and slots[index].panel
                            if targetPanel and targetPanel ~= panel then
                                panel.Visible = false
                                panel = targetPanel
                                panel.Visible = true
                            end
                            local width, height = panel.AbsoluteSize.X, panel.AbsoluteSize.Y
                            if width <= 0 then width = 250 end
                            if height <= 0 then height = 220 end
                            local px, py = resolveColorPanelPosition(btnFor, width, height)
                            panel.Position = UDim2.fromOffset(px, py)
                            
                            local slot = slots[index]
                            local h,s,v = table.unpack(slot.hsv)
                            updateSVBackground(h)
                            if svCursor and sv then svCursor.Position = UDim2.fromOffset(s*(sv.AbsoluteSize.X), (1-v)*(sv.AbsoluteSize.Y)) end
                            if hueGrab and hueSlider then hueGrab.Position = UDim2.fromOffset(math.floor(hueSlider.AbsoluteSize.X/2), h*(hueSlider.AbsoluteSize.Y)) end
                            if rgbBox then local r,g,b = toRGB255(slot.color); rgbBox.Text = string.format("%d, %d, %d", r,g,b) end
                            if hexBox then local r,g,b = toRGB255(slot.color); hexBox.Text = rgbToHex(r,g,b) end
                            
                            setCheckbox(slot.rainbow or false)
                            setPulseCheckbox(slot.pulse or false)
                            
                            if targetPanel then return end
                        end
                        local slot = slots[index]
                        slot.panelOpen = true; open = true; anim = true; activeIndex = index
                        if not slot.panel then
                            
                            local btnAbs = btnFor.AbsolutePosition
                            local btnSize = btnFor.AbsoluteSize
                            local guiInset = SRV("GuiService"):GetGuiInset()
                            local initialX = btnAbs.X
                            local initialY = btnAbs.Y + btnSize.Y + 6 + guiInset.Y
                            
                            slot.panel = Create("TextButton", {AutoButtonColor = false, Text = "", BackgroundColor3 = Theme.Bg, BorderSizePixel = 0, Visible = false, Size = UDim2.fromOffset(0,0), Position = UDim2.fromOffset(initialX, initialY), ZIndex = 12000, Parent = RootGui}, {
                                Create("UICorner", {CornerRadius = UDim.new(0,4)}),
                                
                                Create("UIStroke", {Name = "Stroke", ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = Theme.Stroke, Thickness = 1, Transparency = 0.3})
                            })
							pcall(function() slot.panel:SetAttribute("DendriteNoThemeMap", true) end)
                        
                        
                        panel = slot.panel  
                        
                            local shadow = Create("ImageLabel", {BackgroundTransparency = 1, Image = "rbxassetid://4996891970", ImageColor3 = Theme.Bg, ImageTransparency = 0.85, Size = UDim2.fromScale(1,1), ZIndex = panel.ZIndex - 1, Parent = panel})
                            shadow.ScaleType = Enum.ScaleType.Slice; shadow.SliceCenter = Rect.new(20,20,280,280)

                            
                            local pad = 6
                            
                            local container = Create("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1,-pad*2,1,-pad*2), Position = UDim2.fromOffset(pad,pad), ZIndex = panel.ZIndex + 1, Parent = panel}, {
                                Create("UICorner", {CornerRadius = UDim.new(0,4)})
                            })
                            local content = Create("Frame", {BackgroundTransparency = 1, Size = UDim2.fromScale(1,1), ZIndex = container.ZIndex + 1, Parent = container}, {
                                Create("UIListLayout", {Padding = UDim.new(0,2), FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder})
                            })
                            
                            
                            local leftCol = Create("Frame", {BackgroundTransparency = 1, Size = UDim2.fromOffset(210, 210), ZIndex = content.ZIndex + 1, Parent = content})
                            sv = Create("Frame", {Active = true, BackgroundTransparency = 0, BackgroundColor3 = Color3.fromHSV(0,1,1), Size = UDim2.fromOffset(180, 150), ZIndex = leftCol.ZIndex + 1, Parent = leftCol})
							pcall(function() sv:SetAttribute("DendriteNoThemeMap", true) end)
                            Create("UICorner", {CornerRadius = UDim.new(0,4), Parent = sv})
                            Create("UIStroke", {Color = Theme.Stroke, Thickness = 1, Transparency = 0.3, Parent = sv})
                            
                            svWhite = Create("Frame", {Active = true, BackgroundTransparency = 0, BackgroundColor3 = Color3.fromRGB(255,255,255), Size = UDim2.fromScale(1,1), ZIndex = sv.ZIndex + 1, Parent = sv})
							pcall(function() svWhite:SetAttribute("DendriteNoThemeMap", true) end)
                            local gWhite = Instance.new("UIGradient"); gWhite.Rotation = 0; gWhite.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0,0), NumberSequenceKeypoint.new(1,1)}); gWhite.Parent = svWhite
							pcall(function() gWhite:SetAttribute("DendriteNoThemeMap", true) end)
                            
                            svBlack = Create("Frame", {Active = true, BackgroundTransparency = 0, BackgroundColor3 = Color3.fromRGB(0,0,0), Size = UDim2.fromScale(1,1), ZIndex = sv.ZIndex + 2, Parent = sv})
							pcall(function() svBlack:SetAttribute("DendriteNoThemeMap", true) end)
                            local gBlack = Instance.new("UIGradient"); gBlack.Rotation = 90; gBlack.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0,1), NumberSequenceKeypoint.new(1,0)}); gBlack.Parent = svBlack
							pcall(function() gBlack:SetAttribute("DendriteNoThemeMap", true) end)
                            
                            svCursor = Create("Frame", {BackgroundColor3 = Theme.Bg, Size = UDim2.fromOffset(10,10), AnchorPoint = Vector2.new(0.5,0.5), Position = UDim2.fromOffset(0,0), ZIndex = sv.ZIndex + 3, Parent = sv}, {Create("UICorner", {CornerRadius = UDim.new(1,0)}), Create("UIStroke", {Color = Theme.Accent, Thickness = 1, Transparency = 0})})

                            rgbBox = Create("TextBox", {BackgroundColor3 = Theme.Button, ClearTextOnFocus = false, Text = "", PlaceholderText = "R, G, B", Font = Fonts.Regular, TextSize = 12, TextColor3 = Theme.Text, PlaceholderColor3 = Theme.SubText, Size = UDim2.fromOffset(180, 22), Position = UDim2.fromOffset(0, 160), ZIndex = leftCol.ZIndex + 1, Parent = leftCol}, {Create("UICorner", {CornerRadius = UDim.new(0,3)}), Create("UIStroke", {Color = Theme.Stroke, Thickness = 1, Transparency = 0.55}), Create("UIPadding", {PaddingLeft = UDim.new(0,6), PaddingRight = UDim.new(0,6)})})
                            hexBox = Create("TextBox", {BackgroundColor3 = Theme.Button, ClearTextOnFocus = false, Text = "", PlaceholderText = "#FFFFFF", Font = Fonts.Regular, TextSize = 12, TextColor3 = Theme.Text, PlaceholderColor3 = Theme.SubText, Size = UDim2.fromOffset(180, 22), Position = UDim2.fromOffset(0, 186), ZIndex = leftCol.ZIndex + 1, Parent = leftCol}, {Create("UICorner", {CornerRadius = UDim.new(0,3)}), Create("UIStroke", {Color = Theme.Stroke, Thickness = 1, Transparency = 0.55}), Create("UIPadding", {PaddingLeft = UDim.new(0,6), PaddingRight = UDim.new(0,6)})})

                            
                            local HUE_W, HUE_H = 26, 150
                            local rightCol = Create("Frame", {BackgroundTransparency = 1, Size = UDim2.fromOffset(52, 210), ZIndex = content.ZIndex + 1, Parent = content})
                            
                            
                            hueSlider = Create("Frame", {Active = true, BackgroundTransparency = 0, BackgroundColor3 = Color3.fromRGB(255,255,255), BorderSizePixel = 0, Size = UDim2.fromOffset(HUE_W, HUE_H), Position = UDim2.fromOffset(-12, 0), ZIndex = rightCol.ZIndex + 1, Parent = rightCol}, {Create("UICorner", {CornerRadius = UDim.new(0,4)}), Create("UIStroke", {Color = Theme.Stroke, Thickness = 1, Transparency = 0.3})})
							pcall(function() hueSlider:SetAttribute("DendriteNoThemeMap", true) end)
                            local hueGrad = Instance.new("UIGradient")
                            hueGrad.Color = ColorSequence.new({
                                ColorSequenceKeypoint.new(0.00, Color3.fromHSV(0/6,1,1)),
                                ColorSequenceKeypoint.new(0.17, Color3.fromHSV(1/6,1,1)),
                                ColorSequenceKeypoint.new(0.33, Color3.fromHSV(2/6,1,1)),
                                ColorSequenceKeypoint.new(0.50, Color3.fromHSV(3/6,1,1)),
                                ColorSequenceKeypoint.new(0.67, Color3.fromHSV(4/6,1,1)),
                                ColorSequenceKeypoint.new(0.83, Color3.fromHSV(5/6,1,1)),
                                ColorSequenceKeypoint.new(1.00, Color3.fromHSV(1,1,1)),
                            })
                            hueGrad.Rotation = 90; hueGrad.Parent = hueSlider
							pcall(function() hueGrad:SetAttribute("DendriteNoThemeMap", true) end)
                            hueGrab = Create("Frame", {Active = true, BackgroundColor3 = Theme.Bg, Size = UDim2.fromOffset(HUE_W, 4), AnchorPoint = Vector2.new(0.5,0.5), Position = UDim2.fromOffset(math.floor(HUE_W/2), 0), ZIndex = hueSlider.ZIndex + 1, Parent = hueSlider}, {Create("UIStroke", {Color = Theme.Accent, Thickness = 1, Transparency = 0})})

                                
                            local cbRow = Create("TextButton", {BackgroundTransparency = 1, AutoButtonColor = false, Text = "", Size = UDim2.fromOffset(40, 22), Position = UDim2.fromOffset(190, 160), ZIndex = leftCol.ZIndex + 1, Parent = leftCol})
                            local cbBox = Create("Frame", {BackgroundColor3 = Theme.Button, Size = UDim2.fromOffset(12,12), Position = UDim2.fromOffset(0,5), ZIndex = cbRow.ZIndex + 1, Parent = cbRow}, {Create("UICorner", {CornerRadius = UDim.new(0,2)}), Create("UIStroke", {Color = Theme.Stroke, Thickness = 1, Transparency = 0.3})})
                            cbMark = Create("Frame", {BackgroundColor3 = Theme.Text, Size = UDim2.fromOffset(8,8), AnchorPoint = Vector2.new(0.5,0.5), Position = UDim2.fromOffset(6,6), Visible = false, ZIndex = cbBox.ZIndex + 1, Parent = cbBox}, {Create("UICorner", {CornerRadius = UDim.new(0,2)})})
                            Create("TextLabel", {BackgroundTransparency = 1, Size = UDim2.fromOffset(24,22), Position = UDim2.fromOffset(16,0), Text = "RGB", Font = Fonts.Regular, TextSize = 10, TextColor3 = Theme.SubText, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = cbRow.ZIndex + 1, Parent = cbRow})
                            
                            
                            local pulseRow = Create("TextButton", {BackgroundTransparency = 1, AutoButtonColor = false, Text = "", Size = UDim2.fromOffset(50, 22), Position = UDim2.fromOffset(190, 186), ZIndex = leftCol.ZIndex + 1, Parent = leftCol})
                            local pulseBox = Create("Frame", {BackgroundColor3 = Theme.Button, Size = UDim2.fromOffset(12,12), Position = UDim2.fromOffset(0,5), ZIndex = pulseRow.ZIndex + 1, Parent = pulseRow}, {Create("UICorner", {CornerRadius = UDim.new(0,2)}), Create("UIStroke", {Color = Theme.Stroke, Thickness = 1, Transparency = 0.3})})
                            pulseMark = Create("Frame", {BackgroundColor3 = Theme.Text, Size = UDim2.fromOffset(8,8), AnchorPoint = Vector2.new(0.5,0.5), Position = UDim2.fromOffset(6,6), Visible = false, ZIndex = pulseBox.ZIndex + 1, Parent = pulseBox}, {Create("UICorner", {CornerRadius = UDim.new(0,2)})})
                            Create("TextLabel", {BackgroundTransparency = 1, Size = UDim2.fromOffset(34,22), Position = UDim2.fromOffset(16,0), Text = "Pulse", Font = Fonts.Regular, TextSize = 10, TextColor3 = Theme.SubText, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = pulseRow.ZIndex + 1, Parent = pulseRow})
                            
                            slot.panel = panel

                            
                            local function getScreenPos()
                                local inset = SRV("GuiService"):GetGuiInset()
                                local m = UserInputService:GetMouseLocation()
                                return Vector2.new(m.X - inset.X, m.Y - inset.Y)
                            end
                            local svDragging = false
                            local svDragIndex = nil
                            local function handleSVDown(inp)
                                if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                                    svDragging = true
                                    svDragIndex = activeIndex
                                    
                                    local slot = slots[svDragIndex]
                                    local p = getScreenPos()
                                    local rel = Vector2.new(p.X - sv.AbsolutePosition.X, p.Y - sv.AbsolutePosition.Y)
                                    local s = clamp01(rel.X / math.max(1, sv.AbsoluteSize.X))
                                    local v = 1 - clamp01(rel.Y / math.max(1, sv.AbsoluteSize.Y))
                                    svCursor.Position = UDim2.fromOffset(math.clamp(rel.X,0,sv.AbsoluteSize.X), math.clamp(rel.Y,0,sv.AbsoluteSize.Y))
                                    setHSVDrag(svDragIndex, nil, s, v)
                                    
                                    if slot and Library._rainbowBus and Library._rainbowBus.h then
                                        if slot.rainbow then
                                        local currentH = slot.hsv[1] or 0
                                        slot.hueOffset = (currentH - Library._rainbowBus.h) % 1
                                        end
                                        if slot.pulse then
                                            local currentH = slot.hsv[1] or 0
                                            slot.pulseHueOffset = (currentH - Library._rainbowBus.h) % 1
                                        end
                                    end
                                end
                            end
                            sv.InputBegan:Connect(handleSVDown)
                            svWhite.InputBegan:Connect(handleSVDown)
                            svBlack.InputBegan:Connect(handleSVDown)
                            Library:_connect(UserInputService.InputChanged, function(inp)
                                if svDragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
                                    local p = getScreenPos()
                                    local rel = Vector2.new(p.X - sv.AbsolutePosition.X, p.Y - sv.AbsolutePosition.Y)
                                    local s = clamp01(rel.X / math.max(1, sv.AbsoluteSize.X))
                                    local v = 1 - clamp01(rel.Y / math.max(1, sv.AbsoluteSize.Y))
                                    svCursor.Position = UDim2.fromOffset(math.clamp(rel.X,0,sv.AbsoluteSize.X), math.clamp(rel.Y,0,sv.AbsoluteSize.Y))
                                    setHSVDrag(svDragIndex or activeIndex, nil, s, v)
                                end
                            end)
                            Library:_connect(UserInputService.InputEnded, function(inp)
                                if svDragging and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
                                    svDragging = false
                                    local dragIndex = svDragIndex or activeIndex
                                    local slot = slots[dragIndex]
                                    
                                    if slot and Library._rainbowBus and Library._rainbowBus.h then
                                        local currentH = slot.hsv[1] or 0
                                        if slot.rainbow then slot.hueOffset = (currentH - Library._rainbowBus.h) % 1 end
                                        if slot.pulse then slot.pulseHueOffset = (currentH - Library._rainbowBus.h) % 1 end
                                    end
                                    svDragIndex = nil
                                end
                            end)

                            
                            local hueDragging = false
                            local hueDragIndex = nil
                            local function handleHueDown(inp)
                                if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                                    hueDragging = true
                                    hueDragIndex = activeIndex
                                    local slot = slots[hueDragIndex]
                                    local p = getScreenPos()
                                    local relY = math.clamp(p.Y - hueSlider.AbsolutePosition.Y, 0, hueSlider.AbsoluteSize.Y)
                                    hueGrab.Position = UDim2.fromOffset(math.floor(hueSlider.AbsoluteSize.X/2), relY)
                                    local h = clamp01(relY / math.max(1, hueSlider.AbsoluteSize.Y))
                                    setHSVDrag(hueDragIndex, h, nil, nil)
                                    updateSVBackground(h)
                                    
                                    if slot and Library._rainbowBus and Library._rainbowBus.h then
                                        if slot.rainbow then slot.hueOffset = (h - Library._rainbowBus.h) % 1 end
                                        if slot.pulse then slot.pulseHueOffset = (h - Library._rainbowBus.h) % 1 end
                                    end
                                end
                            end
                            hueSlider.InputBegan:Connect(handleHueDown)
                            hueGrab.InputBegan:Connect(handleHueDown)
                            Library:_connect(UserInputService.InputChanged, function(inp)
                                if hueDragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
                                    local p = getScreenPos()
                                    local relY = math.clamp(p.Y - hueSlider.AbsolutePosition.Y, 0, hueSlider.AbsoluteSize.Y)
                                    hueGrab.Position = UDim2.fromOffset(math.floor(hueSlider.AbsoluteSize.X/2), relY)
                                    local h = clamp01(relY / math.max(1, hueSlider.AbsoluteSize.Y))
                                    local idx = hueDragIndex or activeIndex
                                    setHSVDrag(idx, h, nil, nil)
                                    updateSVBackground(h)
                                end
                            end)
                            Library:_connect(UserInputService.InputEnded, function(inp)
                                if hueDragging and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
                                    hueDragging = false
                                    local dragIndex = hueDragIndex or activeIndex
                                    local slot = slots[dragIndex]
                                    
                                    
                                    if slot and Library._rainbowBus and Library._rainbowBus.h then
                                        local currentH = slot.hsv[1] or 0
                                        if slot.rainbow then slot.hueOffset = (currentH - Library._rainbowBus.h) % 1 end
                                        if slot.pulse then slot.pulseHueOffset = (currentH - Library._rainbowBus.h) % 1 end
                                    end
                                    hueDragIndex = nil
                                end
                            end)

                            
                            rgbBox.FocusLost:Connect(function()
                                local slot = slots[activeIndex]
                                local r,g,b = parseRGBText(rgbBox.Text or "")
                                if r then
                                    r,g,b = math.clamp(r,0,255), math.clamp(g,0,255), math.clamp(b,0,255)
                                    local c = Color3.fromRGB(r,g,b)
                                    local h,s,v = Color3.toHSV(c)
                                    setHSV(activeIndex, h,s,v)
                                    
                                    updateSVBackground(h)
                                    if svCursor and sv then svCursor.Position = UDim2.fromOffset(s*(sv.AbsoluteSize.X), (1-v)*(sv.AbsoluteSize.Y)) end
                                    if hueGrab and hueSlider then hueGrab.Position = UDim2.fromOffset(math.floor(hueSlider.AbsoluteSize.X/2), h*(hueSlider.AbsoluteSize.Y)) end
                                else
                                    local c = slots[activeIndex].color
                                    local rr,gg,bb = toRGB255(c)
                                    rgbBox.Text = string.format("%d, %d, %d", rr,gg,bb)
                                end
                            end)
                            hexBox.FocusLost:Connect(function()
                                local slot = slots[activeIndex]
                                local r,g,b = hexToRGB(hexBox.Text or "")
                                if r then
                                    local c = Color3.fromRGB(r,g,b)
                                    local h,s,v = Color3.toHSV(c)
                                    setHSV(activeIndex, h,s,v)
                                    
                                    updateSVBackground(h)
                                    if svCursor and sv then svCursor.Position = UDim2.fromOffset(s*(sv.AbsoluteSize.X), (1-v)*(sv.AbsoluteSize.Y)) end
                                    if hueGrab and hueSlider then hueGrab.Position = UDim2.fromOffset(math.floor(hueSlider.AbsoluteSize.X/2), h*(hueSlider.AbsoluteSize.Y)) end
                                else
                                    local c = slots[activeIndex].color
                                    hexBox.Text = (function() local r,g,b = toRGB255(c); return rgbToHex(r,g,b) end)()
                                end
                            end)

                            
                            cbRow.MouseButton1Click:Connect(function()
                                local idx = activeIndex
                                local s = slots[idx]
                                
                                local wasRainbow = s.rainbow
                                
                                if wasRainbow then
                                    disableRainbow(idx)
                                else
                                    enableRainbow(idx)
                                end
                            end)
                            
                            
                            pulseRow.MouseButton1Click:Connect(function()
                                local idx = activeIndex
                                local s = slots[idx]
                                
                                local wasPulse = s.pulse
                                
                                if wasPulse then
                                    disablePulse(idx)
                                else
                                    enablePulse(idx)
                                end
                            end)
                        end

                        
                        panel.Visible = true; panel.ClipsDescendants = true
                        
                        if panelBlocker and panelBlocker.Parent then pcall(function() panelBlocker:Destroy() end) end
                        panelBlocker = Create("TextButton", {AutoButtonColor = false, Modal = false, BackgroundTransparency = 1, Text = "", Size = UDim2.fromScale(1,1), Position = UDim2.fromOffset(0,0), ZIndex = (panel.ZIndex or 1) - 1, Parent = RootGui})
                        
                        local function closePanel()
                            if not panel or not panel.Visible then return end
                            panel.Visible = false; open=false; anim=false; disconnectAll()
                            if panelBlocker and panelBlocker.Parent then pcall(function() panelBlocker:Destroy() end) end
                            panelBlocker = nil
                            if Library._openColorPanelClose == closePanel then Library._openColorPanelClose = nil end
                        end
                        if Library._openColorPanelClose and Library._openColorPanelClose ~= closePanel then pcall(Library._openColorPanelClose) end
                        if Library._openColorCtxClose then pcall(Library._openColorCtxClose); Library._openColorCtxClose = nil end
                        Library._openColorPanelClose = closePanel

                        local width, height = 250, 220

                        
                        
                        local function placePanel()
                            local currentWidth = panel.AbsoluteSize.X
                            local currentHeight = panel.AbsoluteSize.Y
                            if currentWidth <= 0 then currentWidth = width end
                            if currentHeight <= 0 then currentHeight = height end
                            local px, py = resolveColorPanelPosition(btnFor, currentWidth, currentHeight)
                            panel.Position = UDim2.fromOffset(px, py)
                        end
                        placePanel()
                        panel.Size = UDim2.fromOffset(width, 0)

                        
                        local slotForUI = slots[index]
                        local h,s,v = table.unpack(slotForUI.hsv)
                        updateSVBackground(h)
                        if svCursor and sv then svCursor.Position = UDim2.fromOffset(s*(sv.AbsoluteSize.X), (1-v)*(sv.AbsoluteSize.Y)) end
                        if hueGrab and hueSlider then hueGrab.Position = UDim2.fromOffset(math.floor(hueSlider.AbsoluteSize.X/2), h*(hueSlider.AbsoluteSize.Y)) end
                        if rgbBox then local r,g,b = toRGB255(slotForUI.color); rgbBox.Text = string.format("%d, %d, %d", r,g,b) end
                        if hexBox then local r,g,b = toRGB255(slotForUI.color); hexBox.Text = rgbToHex(r,g,b) end
                        
                        setCheckbox(slotForUI.rainbow or false)
                        setPulseCheckbox(slotForUI.pulse or false)
                        
                        

                        
                        
                        disconnectAll()
                        table.insert(openConns, panel.InputBegan:Connect(function() end))
                        local tw = T(panel,0.18,{Size = UDim2.fromOffset(width, height)})
                        tw:Play(); tw.Completed:Connect(function() anim=false end)
                        
                        table.insert(openConns, panel:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                            if panel.AbsoluteSize.X > 0 then width = panel.AbsoluteSize.X end
                            if panel.AbsoluteSize.Y > 0 then height = panel.AbsoluteSize.Y end
                            placePanel()
                        end))
                        table.insert(openConns, btnFor:GetPropertyChangedSignal("AbsolutePosition"):Connect(placePanel))
                        table.insert(openConns, btnFor:GetPropertyChangedSignal("AbsoluteSize"):Connect(placePanel))
                        table.insert(openConns, root:GetPropertyChangedSignal("AbsolutePosition"):Connect(placePanel))
                        table.insert(openConns, root:GetPropertyChangedSignal("AbsoluteSize"):Connect(placePanel))
                        anim=false
                        local justOpened = true; task.defer(function() justOpened = false end)
                        
                        
                        if panelBlocker then
                            table.insert(openConns, panelBlocker.MouseButton1Click:Connect(function() closePanel() end))
                            table.insert(openConns, panelBlocker.MouseButton2Click:Connect(function() closePanel() end))
                            table.insert(openConns, panelBlocker.TouchTap:Connect(function() closePanel() end))
                        end
                    end

                    
                    for i,slot in ipairs(slots) do
                        slot.btn.MouseButton1Click:Connect(function() openPanel(slot.btn, i) end)
                        slot.btn.MouseButton2Click:Connect(function()
                            activeIndex = i
                            if Library._openColorCtxClose and Library._openColorCtxClose ~= closeCtx then pcall(Library._openColorCtxClose) end
                            openCtx(slot.btn)
                            Library._openColorCtxClose = function() closeCtx(); if Library._openColorCtxClose then Library._openColorCtxClose = nil end end
                        end)
                        slot.btn.InputBegan:Connect(function(inp)
                            if inp.UserInputType == Enum.UserInputType.MouseButton2 then
                                activeIndex = i
                                if Library._openColorCtxClose and Library._openColorCtxClose ~= closeCtx then pcall(Library._openColorCtxClose) end
                                openCtx(slot.btn)
                                Library._openColorCtxClose = function() closeCtx(); if Library._openColorCtxClose then Library._openColorCtxClose = nil end end
                            end
                        end)
                    end

                    
                    local Colorpicker = { 
                        id = id, 
                        _cb = cb,
                        _slots = slots,
                        _doSync = (doSync == true),
                        _enableRainbow = enableRainbow,
                        _enablePulse = enablePulse,
                        _disableRainbow = disableRainbow,
                        _disablePulse = disablePulse
                    }
                    
                    function Colorpicker:_getActiveIndex()
                        return activeIndex or 1
                    end
                    function Colorpicker:_RestoreConfig(value, silent)
                        local callback = cb
                        local restoring = Library._restoringConfig
                        Library._restoringConfig = true
                        cb = nil
                        local ok, err = pcall(function()
                            for i, slot in ipairs(slots) do
                                disableRainbow(i)
                                disablePulse(i)
                                local entry = value.slots and value.slots[i]
                                local color = entry and entry.color or value.colors and value.colors[i]
                                if color ~= nil then
                                    color = Library._deserialize(color)
                                    self:Set(color, i, true)
                                end
                                local rainbow = entry and entry.rainbow == true or value.rainbow and value.rainbow[i] == true
                                local pulse = entry and entry.pulse == true or value.pulse and value.pulse[i] == true
                                if pulse then enablePulse(i) elseif rainbow then enableRainbow(i) end
                                slot.hueOffset = tonumber(entry and entry.hueOffset or value.hueOffsets and value.hueOffsets[i]) or 0
                                slot.pulseHueOffset = tonumber(entry and entry.pulseHueOffset or value.pulseHueOffsets and value.pulseHueOffsets[i]) or 0
                                if color ~= nil then self:Set(color, i, true) end
                                updateSlotUI(i)
                            end
                            if open and slots[activeIndex] then
                                setCheckbox(slots[activeIndex].rainbow == true)
                                setPulseCheckbox(slots[activeIndex].pulse == true)
                            end
                        end)
                        cb = callback
                        Library._restoringConfig = restoring
                        if not ok then error(err, 0) end
                        if not silent and type(callback) == "function" then
                            for i, slot in ipairs(slots) do callback(slot.color, i) end
                        end
                    end
                    function Colorpicker:Get(index)
                        if index then return self._slots[index] and self._slots[index].color end
                        if #self._slots == 1 then return self._slots[1].color end
                        local arr = {}
                        for i,s in ipairs(self._slots) do arr[i] = s.color end
                        return arr
                    end
                    function Colorpicker:Set(value, index, silent)
                        local function setOne(i, c)
                            local h,s,v = Color3.toHSV(c)
                            self._slots[i].hsv = {h,s,v}
                            self._slots[i].color = c
                            self._slots[i].fill.BackgroundColor3 = c
                            if not silent and type(cb)=="function" then pcall(cb, c, i) end
                        end
                        if index then
                            local c = colorFromAny(value)
                            setOne(index, c)
                        else
                            if type(value) == "table" and #value > 0 then
                                for i=1, math.min(#value, #self._slots) do setOne(i, colorFromAny(value[i])) end
                            else
                                local c = colorFromAny(value)
                                for i=1, #self._slots do setOne(i, c) end
                            end
                        end
                    end
                    function Colorpicker:SetRainbow(on, index)
                        if not index then index = self:_getActiveIndex() end
                        if on == true then
                            enableRainbow(index)
                        else
                            disableRainbow(index)
                        end
                    end
                    function Colorpicker:SetPulse(on, index)
                        if not index then index = self:_getActiveIndex() end
                        if on == true then
                            enablePulse(index)
                        else
                            disablePulse(index)
                        end
                    end

                    
                    for i=1,#slots do
                        local h,s,v = Color3.toHSV(slots[i].color)
                        slots[i].hsv = {h,s,v}
                        
                    end

                    Colorpicker._configNotify = function(self)
                        if type(cb) == "function" then for i, slot in ipairs(self._slots) do cb(slot.color, i) end end
                    end
                    Library:_registerControl(Colorpicker)
                    table.insert(Group._controls, Colorpicker)
                    registerSearch(label)
                    return Colorpicker
                end

                
                function Group:AddKeybindToggle(o)
                    o = o or {}
                    local label = tostring(o.Name or "Keybind Toggle")
                    local cb = o.Callback
                    local defaultKey = o.Default or o.Key
                    if typeof(defaultKey) ~= "EnumItem" and type(defaultKey) == "string" then
                        defaultKey = ParseKeyFromString(defaultKey) or defaultKey
                    end
                    local function normalizeKeybindMode(m)
                        if type(m) ~= "string" then return nil end
                        m = m:lower()
                        if m == "hold" then return "Hold" end
                        if m == "toggle" then return "Toggle" end
                        if m == "always" then return "Always" end
                        return nil
                    end

                    local mode = normalizeKeybindMode(o.Mode) or "Hold"
                    local defaultToggleEnabled = (o.DefaultToggle ~= nil) and o.DefaultToggle or false
                    local id = o.Flag and tostring(o.Flag) or ("%s/%s/%s/%s"):format(Category.Name, Page.Name, Group.Name, label)
                    
                    
                    local keyNames = {
                        [Enum.KeyCode.LeftShift] = "LShift", [Enum.KeyCode.RightShift] = "RShift",
                        [Enum.KeyCode.LeftControl] = "LCtrl", [Enum.KeyCode.RightControl] = "RCtrl", 
                        [Enum.KeyCode.LeftAlt] = "LAlt", [Enum.KeyCode.RightAlt] = "RAlt",
                        [Enum.KeyCode.CapsLock] = "Caps", [Enum.KeyCode.Tab] = "Tab",
                        [Enum.KeyCode.Backspace] = "Backspace", [Enum.KeyCode.Return] = "Enter",
                        [Enum.KeyCode.Space] = "Space", [Enum.KeyCode.Escape] = "Esc",
                        [Enum.KeyCode.Insert] = "Ins", [Enum.KeyCode.Delete] = "Del",
                        [Enum.KeyCode.Home] = "Home", [Enum.KeyCode.End] = "End",
                        [Enum.KeyCode.PageUp] = "PgUp", [Enum.KeyCode.PageDown] = "PgDn",
                        [Enum.KeyCode.Up] = "↑", [Enum.KeyCode.Down] = "↓", 
                        [Enum.KeyCode.Left] = "←", [Enum.KeyCode.Right] = "→",
                        [Enum.KeyCode.F1] = "F1", [Enum.KeyCode.F2] = "F2", [Enum.KeyCode.F3] = "F3",
                        [Enum.KeyCode.F4] = "F4", [Enum.KeyCode.F5] = "F5", [Enum.KeyCode.F6] = "F6",
                        [Enum.KeyCode.F7] = "F7", [Enum.KeyCode.F8] = "F8", [Enum.KeyCode.F9] = "F9",
                        [Enum.KeyCode.F10] = "F10", [Enum.KeyCode.F11] = "F11", [Enum.KeyCode.F12] = "F12"
                    }
                    
                    
                    local mouseButtonNames = {
                        [Enum.UserInputType.MouseButton1] = "Mouse1",
                        [Enum.UserInputType.MouseButton2] = "Mouse2"
                    }
                    
                    local function getKeyName(keyCode, inputType)
                        
                        if type(keyCode) == "table" then
                            local parts = {}
                            for _, part in ipairs(keyCode) do
                                if typeof(part) == "EnumItem" then
                                    if part.EnumType == Enum.UserInputType then
                                        table.insert(parts, mouseButtonNames[part] or tostring(part))
                                    else
                                        table.insert(parts, part.Name or tostring(part))
                                    end
                                else
                                    table.insert(parts, tostring(part))
                                end
                            end
                            return table.concat(parts, " + ")
                        end

                        
                        
                        if inputType and mouseButtonNames[inputType] then 
                            return mouseButtonNames[inputType] 
                        end
                        if keyNames[keyCode] then return keyNames[keyCode] end
                        local name = tostring(keyCode):match("Enum%.KeyCode%.(.+)")
                        
                        if name and name:match("^Keypad%d$") then return name end
                        if name == "KeypadPlus" then return "Keypad+" end
                        if name == "KeypadMinus" then return "Keypad-" end
                        if name == "KeypadMultiply" then return "Keypad*" end
                        if name == "KeypadDivide" then return "Keypad/" end
                        if name == "KeypadPeriod" then return "Keypad." end
                        return name or "None"
                    end
                    
                    
                    local currentKey = defaultKey
                    local currentInputType = nil 
                    local isToggled
                    local isBinding = false
                    local isHolding = false
                    local keybindToggleState = false
                    local connections = {}
                    local updateKeybindTracking
                    local setupKeybindListener

                    if mode == "Always" then
                        isToggled = true
                        keybindToggleState = true
                    else
                        isToggled = defaultToggleEnabled
                    end
                    
                    
                    local rowH = 30
                    local row = Create("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1,-2,0,rowH), Position = UDim2.fromOffset(0,nextY(rowH)), Parent = gFrame})
                    Create("TextLabel", {BackgroundTransparency = 1, Size = UDim2.new(0.42,-6,1,0), Text = label, Font = Fonts.Medium, TextSize = 13, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, Parent = row})
                    
                    
                    local rightContainer = Create("Frame", {BackgroundTransparency = 1, Size = UDim2.new(0.58,-4,1,0), Position = UDim2.new(0.42,4,0,0), Parent = row})
                    local rightLayout = Create("UIListLayout", {Parent = rightContainer, FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0,8), HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Center})
                    
                    
                    local keybindBtn = Create("TextButton", {BackgroundColor3 = Theme.Button, AutoButtonColor = false, Size = UDim2.fromOffset(60, 18), Text = (currentKey or currentInputType) and Library.FormatKeyName(getKeyName(currentKey, currentInputType)) or "...", Font = Fonts.Regular, TextSize = 11, TextColor3 = Theme.SubText, Parent = rightContainer}, {Create("UICorner", {CornerRadius = UDim.new(0,4)}), Create("UIStroke", {Name = "Stroke", Color = Theme.Stroke, Thickness = 1, Transparency = 0.3})})
                    
                    local focusBar = Create("Frame", {BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Size = UDim2.new(0,0,0,2), AnchorPoint = Vector2.new(0,1), Position = UDim2.new(0,0,1,0), BackgroundTransparency = 1, Parent = keybindBtn})
                    local stroke = keybindBtn:FindFirstChild("Stroke")
                    
                    
                    local toggleContainer = Create("TextButton", {BackgroundTransparency = 1, AutoButtonColor = false, Text = "", Size = UDim2.fromOffset(40, 18), Parent = rightContainer})
                    local shell = Create("Frame", {BackgroundColor3 = Color3.fromRGB(50,50,50), Size = UDim2.fromScale(1,1), Parent = toggleContainer})
                    local shellCorner = Create("UICorner", {CornerRadius = UDim.new(0,4), Parent = shell})
                    local recess = Create("Frame", {BackgroundColor3 = Theme.Bg, Size = UDim2.fromOffset(36,14), Position = UDim2.fromOffset(2,2), Parent = shell})
                    local recessCorner = Create("UICorner", {CornerRadius = UDim.new(0,4), Parent = recess})
                    local accentFill = Create("Frame", {BackgroundColor3 = Theme.Accent, BackgroundTransparency = 1, Size = UDim2.fromScale(1,1), Parent = shell})
                    local accentCorner = Create("UICorner", {CornerRadius = UDim.new(0,4), Parent = accentFill})
                    pcall(function() accentFill:SetAttribute("DendriteNoBgImage", true) end)
                    local knob = Create("Frame", {BackgroundColor3 = Theme.Scrollbar, Size = UDim2.fromOffset(12,12), Position = UDim2.new(0,4,0.5,0), AnchorPoint = Vector2.new(0,0.5), Parent = shell})
                    local knobCorner = Create("UICorner", {CornerRadius = UDim.new(1,0), Parent = knob})
                    local shellStroke = Create("UIStroke", {Color = Theme.Stroke, Thickness = 1, Transparency = 0.45, Parent = shell})
                    local shellHighlight = Create("Frame", {BackgroundColor3 = Color3.fromRGB(255,255,255), BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, -8, 0, 1), Position = UDim2.fromOffset(4, 3), Parent = shell})
                    local highlightCorner = Create("UICorner", {CornerRadius = UDim.new(0,4), Parent = shellHighlight})

                    local function keybindToggleMetrics()
                        if Library and Library.GetRoundToggles and Library:GetRoundToggles() then
                            return { corner = UDim.new(1, 0), knobSize = UDim2.fromOffset(14, 14), offX = 3, onX = -17 }
                        end
                        return { corner = UDim.new(0, 4), knobSize = UDim2.fromOffset(12, 12), offX = 4, onX = -16 }
                    end

                    local function isRoundToggleStyle()
                        return Library and Library.GetRoundToggles and Library:GetRoundToggles()
                    end

                    local function keybindTogglePalette(isOn)
                        if isOn then
                            return Color3.fromRGB(50,50,50), Theme.Bg, Theme.Accent, Theme.Text, Theme.Stroke, 1, 0
                        end
                        return isRoundToggleStyle() and Theme.Bg or Color3.fromRGB(50,50,50), Theme.Bg, Theme.Accent, Theme.Scrollbar, Theme.Stroke, 1, 1
                    end

                    local function applyKeybindToggleStyle(immediate)
                        local m = keybindToggleMetrics()
                        shellCorner.CornerRadius = m.corner
                        recessCorner.CornerRadius = m.corner
                        accentCorner.CornerRadius = m.corner
                        highlightCorner.CornerRadius = m.corner
                        knobCorner.CornerRadius = UDim.new(1,0)
                        local visualOn = (mode == "Always") and true or (isToggled == true)
                        local targetPos = visualOn and UDim2.new(1, m.onX, 0.5, 0) or UDim2.new(0, m.offX, 0.5, 0)
                        local track, recessColor, accentColor, knobColor, strokeColor, highlightT, accentT = keybindTogglePalette(visualOn)
                        if immediate then
                            knob.Size = m.knobSize
                            knob.Position = targetPos
                            shell.BackgroundColor3 = track
                            recess.BackgroundColor3 = recessColor
                            recess.BackgroundTransparency = isRoundToggleStyle() and 1 or 0
                            accentFill.BackgroundColor3 = accentColor
                            accentFill.BackgroundTransparency = accentT
                            knob.BackgroundColor3 = knobColor
                            shellStroke.Color = strokeColor
                            shellHighlight.BackgroundTransparency = highlightT
                        else
                            T(knob, 0.16, {Size = m.knobSize, Position = targetPos, BackgroundColor3 = knobColor}):Play()
                            T(shell, 0.16, {BackgroundColor3 = track}):Play()
                            T(recess, 0.16, {BackgroundColor3 = recessColor, BackgroundTransparency = isRoundToggleStyle() and 1 or 0}):Play()
                            T(accentFill, 0.22, {BackgroundColor3 = accentColor, BackgroundTransparency = accentT}):Play()
                            T(shellStroke, 0.2, {Color = strokeColor}):Play()
                            T(shellHighlight, 0.18, {BackgroundTransparency = highlightT}):Play()
                        end
                    end
                    
                    
                    
                    
                    toggleContainer.MouseEnter:Connect(function()
                        local hoverColor = isRoundToggleStyle() and Theme.Bg:Lerp(Color3.fromRGB(255,255,255), 0.06) or Color3.fromRGB(58,58,58)
                        T(shell,0.15,{BackgroundColor3 = hoverColor}):Play()
                    end)
                    toggleContainer.MouseLeave:Connect(function()
                        applyKeybindToggleStyle(false)
                    end)
                    
                    
                    
                    local function updateToggleVisual()
                        applyKeybindToggleStyle(false)
                    end

                    if Library and Library._registerToggleStyleListener then
                        Library:_registerToggleStyleListener(function(_, immediate)
                            applyKeybindToggleStyle(immediate)
                        end)
                    else
                        applyKeybindToggleStyle(true)
                    end
                    
                    local function updateKeybindVisual()
                        if isBinding then
                            keybindBtn.Text = "..."
                            keybindBtn.TextColor3 = Theme.Text
                            keybindBtn.Font = Fonts.Regular
                            
                            if focusBar then
                                focusBar.BackgroundTransparency = 0
                                focusBar.Size = UDim2.new(0,0,0,2)
                                T(focusBar,0.20,{Size = UDim2.new(1,0,0,2)}):Play()
                            end
                            if stroke then T(stroke,0.15,{Transparency = 0.18}):Play() end
                        else
                            
                            if (currentKey == nil and currentInputType == nil) then
                                keybindBtn.Text = "..."
                                keybindBtn.TextColor3 = Theme.SubText
                            elseif type(currentKey) == "table" then
                                local parts = {}
                                for _, v in ipairs(currentKey) do
                                    if typeof(v) == "EnumItem" then
                                        if v.EnumType == Enum.UserInputType then
                                            table.insert(parts, mouseButtonNames[v] or tostring(v))
                                        else
                                            table.insert(parts, getKeyName(v, nil))
                                        end
                                    else
                                        table.insert(parts, tostring(v))
                                    end
                                end
                                keybindBtn.Text = table.concat(parts, " + ")
                                keybindBtn.TextColor3 = Theme.Text
                            else
                                keybindBtn.Text = Library.FormatKeyName(getKeyName(currentKey, currentInputType))
                                keybindBtn.TextColor3 = currentKey and Theme.Text or Theme.SubText
                            end
                            keybindBtn.Font = Fonts.Regular
                            
                            local textService = SRV("TextService")
                            local textSize = textService:GetTextSize(keybindBtn.Text, 11, Fonts.Regular, Vector2.new(math.huge, 18))
                            keybindBtn.Size = UDim2.fromOffset(math.max(40, textSize.X + 12), 18)
                            
                            if focusBar then
                                local tw1 = T(focusBar,0.18,{Size = UDim2.new(0,0,0,2)})
                                tw1:Play()
                                tw1.Completed:Connect(function()
                                    if focusBar.Parent then focusBar.BackgroundTransparency = 1 end
                                end)
                            end
                            if stroke then T(stroke,0.18,{Transparency = 0.3}):Play() end
                        end
                    end
                    
                    
                    local function disconnectAll()
                        for _, conn in pairs(connections) do
                            if conn then pcall(function() conn:Disconnect() end) end
                        end
                        table.clear(connections)
                    end
                    
                    local function startBinding()
                        if isBinding then return end
                        isBinding = true
                        updateKeybindVisual()
                        disconnectAll()
                        
                        
                        table.insert(connections, UserInputService.InputBegan:Connect(function(input, gameProcessed)
                            if gameProcessed then return end
                            if input.UserInputType == Enum.UserInputType.Keyboard then
                                if input.KeyCode == Enum.KeyCode.Escape then
                                    
                                    isBinding = false
                                    if updateKeybindVisual then updateKeybindVisual() end
                                    if disconnectAll then disconnectAll() end
                                    if setupKeybindListener then setupKeybindListener() end
                                else
                                    
                                    local capture = {input.KeyCode}
                                    local tempConn
                                    tempConn = UserInputService.InputBegan:Connect(function(i, gp)
                                        if gp then return end
                                        if i.UserInputType == Enum.UserInputType.Keyboard then
                                            if i.KeyCode ~= Enum.KeyCode.Unknown and i.KeyCode ~= Enum.KeyCode.Escape then
                                                table.insert(capture, i.KeyCode)
                                            end
                                        elseif i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.MouseButton2 then
                                            
                                            table.insert(capture, i.UserInputType)
                                        end
                                    end)

                                    task.delay(0.22, function()
                                        if tempConn then pcall(function() tempConn:Disconnect() end); tempConn = nil end
                                        if isBinding then
                                            
                                            local seen = {}
                                            local out = {}
                                            for _, v in ipairs(capture) do
                                                local s = tostring(v)
                                                if not seen[s] then seen[s] = true; table.insert(out, v) end
                                            end
                                            
                                            if #out > 2 then out = { out[1], out[2] } end
                                            if #out == 1 then
                                                currentKey = out[1]
                                                currentInputType = nil
                                            elseif #out > 1 then
                                                currentKey = out
                                                currentInputType = nil
                                            end
                                            isBinding = false
                                            if updateKeybindVisual then updateKeybindVisual() end
                                            if disconnectAll then disconnectAll() end
                                            if setupKeybindListener then setupKeybindListener() end
                                        end
                                    end)
                                end
                            elseif input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.MouseButton2 then
                                
                                currentKey = nil
                                currentInputType = input.UserInputType
                                isBinding = false
                                if updateKeybindVisual then updateKeybindVisual() end
                                if disconnectAll then disconnectAll() end
                                if setupKeybindListener then setupKeybindListener() end
                            end
                        end))
                        
                        
                        table.insert(connections, UserInputService.InputBegan:Connect(function(input)
                            if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == Enum.KeyCode.Escape and isBinding then
                                isBinding = false
                                if updateKeybindVisual then updateKeybindVisual() end
                                if disconnectAll then disconnectAll() end
                                if setupKeybindListener then setupKeybindListener() end
                            end
                        end))
                    end
                    
                    setupKeybindListener = function(silent)
                        disconnectAll()
                        
                        if mode == "Always" then
                            
                            isToggled = true
                            keybindToggleState = true
                            updateToggleVisual()

                            if updateKeybindTracking ~= nil then
                                updateKeybindTracking({ active = true, toggleEnabled = true })
                            end
                            
                            if not silent and type(cb) == "function" then
                                pcall(cb, true, currentKey or currentInputType)
                            end
                            return
                        end
                        
                        
                        local function comboContainsPart(value, input)
                            if not value then return false end
                            if typeof(value) == "EnumItem" then
                                if value.EnumType == Enum.KeyCode then
                                    return input.KeyCode == value
                                elseif value.EnumType == Enum.UserInputType then
                                    return input.UserInputType == value
                                end
                                return false
                            elseif type(value) == "table" then
                                for _, part in ipairs(value) do
                                    if typeof(part) == "EnumItem" then
                                        if part.EnumType == Enum.KeyCode and input.KeyCode == part then return true end
                                        if part.EnumType == Enum.UserInputType and input.UserInputType == part then return true end
                                    end
                                end
                            end
                            return false
                        end

                        local function comboMatchesOnBegin(value, input)
                            if not value then return false end
                            if typeof(value) == "EnumItem" then
                                if value.EnumType == Enum.KeyCode then
                                    return input.KeyCode == value
                                elseif value.EnumType == Enum.UserInputType then
                                    return input.UserInputType == value
                                end
                                return false
                            elseif type(value) == "table" then
                                if not comboContainsPart(value, input) then return false end
                                for _, part in ipairs(value) do
                                    if typeof(part) == "EnumItem" then
                                        if part.EnumType == Enum.KeyCode then
                                            if not (UserInputService:IsKeyDown(part) or input.KeyCode == part) then
                                                return false
                                            end
                                        elseif part.EnumType == Enum.UserInputType then
                                            if part == Enum.UserInputType.MouseButton1 or part == Enum.UserInputType.MouseButton2 then
                                                if not (UserInputService:IsMouseButtonPressed(part) or input.UserInputType == part) then
                                                    return false
                                                end
                                            else
                                                if input.UserInputType ~= part then
                                                    return false
                                                end
                                            end
                                        end
                                    end
                                end
                                return true
                            end
                            return false
                        end

                        table.insert(connections, UserInputService.InputBegan:Connect(function(input, gameProcessed)
                            if gameProcessed then return end
                            if not isToggled then return end  

                            local matches = false
                            if currentInputType then
                                matches = input.UserInputType == currentInputType
                            else
                                matches = comboMatchesOnBegin(currentKey, input)
                            end

                            if not matches then return end

                            if mode == "Toggle" then
                                
                                keybindToggleState = not keybindToggleState
                                
                                if updateKeybindTracking ~= nil then
                                    updateKeybindTracking({ active = (isToggled and keybindToggleState) or false, toggleEnabled = isToggled })
                                end
                                if type(cb) == "function" then
                                    pcall(cb, (isToggled and keybindToggleState) or false, currentKey or currentInputType)
                                end
                            elseif mode == "Hold" then
                                isHolding = true
                                if updateKeybindTracking ~= nil then
                                    updateKeybindTracking({ active = true, toggleEnabled = isToggled })
                                end
                                if type(cb) == "function" then
                                    pcall(cb, true, currentKey or currentInputType)
                                end
                            end
                        end))
                        
                        if mode == "Hold" then
                            table.insert(connections, UserInputService.InputEnded:Connect(function(input, gameProcessed)
                                if not isToggled then return end  
                                local matches = false
                                if currentInputType then
                                    matches = input.UserInputType == currentInputType
                                else
                                    matches = comboContainsPart(currentKey, input)
                                end
                                if not matches then return end
                                isHolding = false
                                if updateKeybindTracking ~= nil then
                                    updateKeybindTracking({ active = false, toggleEnabled = isToggled })
                                end
                                if type(cb) == "function" then
                                    pcall(cb, false, currentKey or currentInputType)
                                end
                            end))
                        end
                    end
                    
                    
                    toggleContainer.MouseButton1Click:Connect(function()
                        if mode == "Always" then return end 
                        isToggled = not (isToggled == true)
                        if not isToggled then
                            isHolding = false
                            keybindToggleState = false
                        end
                        updateToggleVisual()
                        if updateKeybindTracking ~= nil then
                            local activeNow
                            if mode == "Hold" then
                                activeNow = isToggled and isHolding or false
                            elseif mode == "Toggle" then
                                activeNow = isToggled and keybindToggleState or false
                            else
                                activeNow = false
                            end
                            updateKeybindTracking({ toggleEnabled = isToggled, active = activeNow })
                        end
                        if not isToggled and type(cb) == "function" then
                            pcall(cb, false, currentKey or currentInputType)
                        end
                        
                    end)
                    
                    
                    local ctxMenu, ctxOpen = nil, false
                    local ctxBlocker = nil
                    local ctxConns = {}
                    local function ctxDisconnectAll()
                        for i=#ctxConns,1,-1 do ctxConns[i]:Disconnect(); table.remove(ctxConns,i) end
                    end
                    local function closeCtx()
                        if not ctxOpen or not ctxMenu then return end
                        ctxOpen = false
                        ctxDisconnectAll()
                        if ctxBlocker and ctxBlocker.Parent then pcall(function() ctxBlocker:Destroy() end) end
                        ctxBlocker = nil
                        pcall(function() if ctxMenu then ctxMenu:Destroy() end end)
                        ctxMenu = nil
                        if Library._openKeybindCtxClose == closeCtx then Library._openKeybindCtxClose = nil end
                    end
                    local function openCtx()
                        if Library._openKeybindCtxClose and Library._openKeybindCtxClose ~= closeCtx then pcall(Library._openKeybindCtxClose) end
                        closeCtx()
                        if ctxMenu then pcall(function() ctxMenu:Destroy() end); ctxMenu=nil end
                        
                        local menuZBase = 12000
                        ctxBlocker = Create("TextButton", {AutoButtonColor = false, Modal = false, BackgroundTransparency = 1, Text = "", Size = UDim2.fromScale(1,1), Position = UDim2.fromOffset(0,0), ZIndex = menuZBase, Parent = RootGui})
                        table.insert(ctxConns, ctxBlocker.MouseButton1Click:Connect(function() closeCtx() end))
                        table.insert(ctxConns, ctxBlocker.MouseButton2Click:Connect(function() closeCtx() end))
                        table.insert(ctxConns, ctxBlocker.TouchTap:Connect(function() closeCtx() end))
                        
                        local textService = SRV("TextService")
                        local labelFont = Fonts.Medium
                        local labelSize = 12
                        local sidePad, vPad, gap, itemH = 10, 6, 2, 24
                        local function measure(text)
                            local sz = textService:GetTextSize(text or "", labelSize, labelFont, Vector2.new(1000, itemH))
                            return sz.X
                        end
                        local maxTextW = math.max(measure("Hold"), measure("Toggle"), measure("Always"))
                        local menuW = math.clamp(math.floor(maxTextW + (sidePad*2) + 24), 100, 160) 
                        
                        ctxMenu = Create("Frame", {BackgroundColor3 = Theme.Bg, BackgroundTransparency = 0, BorderSizePixel = 0, Size = UDim2.fromOffset(menuW,0), ZIndex = menuZBase + 1, ClipsDescendants = true, Parent = RootGui}, {
                            Create("UICorner", {CornerRadius = UDim.new(0,6)}),
                            Create("UIStroke", {Color = Theme.Stroke, Thickness = 1, Transparency = 0.40})
                        })
                        local shadow = Create("ImageLabel", {BackgroundTransparency = 1, Image = "rbxassetid://4996891970", ImageColor3 = Theme.Bg, ImageTransparency = 0.92, Size = UDim2.fromScale(1,1), ZIndex = (ctxMenu.ZIndex or 1)-1, Parent = ctxMenu})
                        shadow.ScaleType = Enum.ScaleType.Slice; shadow.SliceCenter = Rect.new(20,20,280,280)
                        
                        local content = Create("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, -(sidePad*2), 1, -(vPad*2)), Position = UDim2.fromOffset(sidePad, vPad), ZIndex = ctxMenu.ZIndex + 1, Parent = ctxMenu}, {
                            Create("UIListLayout", {Padding = UDim.new(0,gap), SortOrder = Enum.SortOrder.LayoutOrder})
                        })
                        
                        local function createModeItem(modeText, isSelected)
                            local btn = Create("TextButton", {AutoButtonColor = false, BackgroundTransparency = 0, BackgroundColor3 = Theme.Bg, Size = UDim2.new(1,0,0,itemH), Text = "", ZIndex = content.ZIndex + 1, Parent = content}, {
                                Create("UICorner", {CornerRadius = UDim.new(0,4)}),
                                Create("UIPadding", {PaddingLeft = UDim.new(0,8), PaddingRight = UDim.new(0,8)})
                            })
                            local textLabel = Create("TextLabel", {BackgroundTransparency = 1, Size = UDim2.new(1,0,1,0), Position = UDim2.fromOffset(0,0), Text = modeText, Font = labelFont, TextSize = labelSize, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Theme.Text, Parent = btn})
                            local underline = Create("Frame", {BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Size = UDim2.new(0, isSelected and 1 or 0, 0, 1), AnchorPoint = Vector2.new(0,1), Position = UDim2.new(0,0,1,-1), Parent = btn})
                            if isSelected then T(underline, 0.2, {Size = UDim2.new(0.8, 0, 0, 1)}):Play() end

                            btn.MouseEnter:Connect(function() T(btn,0.10,{BackgroundColor3 = Theme.Hover}):Play() end)
                            btn.MouseLeave:Connect(function() T(btn,0.10,{BackgroundColor3 = Theme.Bg}):Play() end)
                            btn.MouseButton1Click:Connect(function()
                                if mode ~= modeText then
                                    mode = modeText
                                    setupKeybindListener()
                                end
                                
                                closeCtx()
                            end)
                            return btn
                        end

                        
                        createModeItem("Hold", mode == "Hold")
                        createModeItem("Toggle", mode == "Toggle")
                        createModeItem("Always", mode == "Always")

                        
                        local menuH = (itemH * 3) + (gap * 2) + (vPad * 2) + 1
                        ctxMenu.Size = UDim2.fromOffset(menuW, menuH)
                        local btnAbs = keybindBtn.AbsolutePosition
                        local btnSize = keybindBtn.AbsoluteSize
                        local guiInset = SRV("GuiService"):GetGuiInset()
                        local px = btnAbs.X
                        local py = btnAbs.Y - menuH - 6 + guiInset.Y
                        ctxMenu.Position = UDim2.fromOffset(px, py)
                        Library._openKeybindCtxClose = closeCtx
                        ctxOpen = true
                    end

                    
                    keybindBtn.MouseButton1Click:Connect(function()
                        if isBinding then
                            
                            currentKey = nil
                            currentInputType = Enum.UserInputType.MouseButton1
                            isBinding = false
                            if updateKeybindVisual then updateKeybindVisual() end
                            if disconnectAll then disconnectAll() end
                            if setupKeybindListener then setupKeybindListener() end
                        else
                            
                            startBinding()
                        end
                    end)
                    keybindBtn.MouseButton2Click:Connect(function()
                        if isBinding then
                            
                            currentKey = nil
                            currentInputType = Enum.UserInputType.MouseButton2
                            isBinding = false
                            if updateKeybindVisual then updateKeybindVisual() end
                            if disconnectAll then disconnectAll() end
                            if setupKeybindListener then setupKeybindListener() end
                        elseif not isBinding then  
                            
                            openCtx()
                        end
                    end)
                    
                    
                    local KeybindToggle = { id = id }
                    local keybindId = nil 
                    
                    
                    local function updateKeybindTracking(updates)
                        if keybindId and Library._keybinds and Library._keybinds[keybindId] then
                            Library:_updateKeybind(keybindId, updates)
                        end
                    end
                    
                    
                    setupKeybindListener()
                    updateToggleVisual()
                    updateKeybindVisual()
                    
                    function KeybindToggle:GetKey()
                        return currentKey
                    end
                    
                    function KeybindToggle:SetKey(keyCode, silent)
                        if keyCode == false then
                            currentKey, currentInputType = nil, nil
                            updateKeybindVisual()
                            if not silent then setupKeybindListener() end
                            return
                        end
                        if type(keyCode) == "table" then
                            local keys = {}
                            for _, key in ipairs(keyCode) do
                                if type(key) == "string" then key = ParseKeyFromString(key) end
                                if typeof(key) == "EnumItem" and #keys < 2 then keys[#keys + 1] = key end
                            end
                            currentKey, currentInputType = keys, nil
                            updateKeybindVisual()
                            if not silent then setupKeybindListener() end
                            return
                        end
                        if type(keyCode) == "string" then
                            local parsed = ParseKeyFromString(keyCode)
                            keyCode = parsed or keyCode
                        end
                        if typeof(keyCode) == "EnumItem" then
                            if keyCode.EnumType == Enum.KeyCode then
                                currentKey = keyCode
                                currentInputType = nil
                                if updateKeybindVisual then updateKeybindVisual() end
                                if not silent and setupKeybindListener then setupKeybindListener() end
                            elseif keyCode.EnumType == Enum.UserInputType and (keyCode == Enum.UserInputType.MouseButton1 or keyCode == Enum.UserInputType.MouseButton2) then
                                currentKey = nil
                                currentInputType = keyCode
                                if updateKeybindVisual then updateKeybindVisual() end
                                if not silent and setupKeybindListener then setupKeybindListener() end
                            end
                        end
                    end
                    
                    function KeybindToggle:GetToggle()
                        if mode == "Always" then return true end
                        return isToggled == true
                    end
                    
                    function KeybindToggle:SetToggle(state, silent)
                        if mode == "Always" then return end
                        isToggled = state and true or false
                        if not isToggled then
                            isHolding = false
                            keybindToggleState = false
                        end
                        updateToggleVisual()
                        if updateKeybindTracking ~= nil then
                            local activeNow
                            if mode == "Hold" then
                                activeNow = isToggled and isHolding or false
                            elseif mode == "Toggle" then
                                activeNow = isToggled and keybindToggleState or false
                            else
                                activeNow = false
                            end
                            updateKeybindTracking({ toggleEnabled = isToggled, active = activeNow })
                        end
                        if not silent and type(cb) == "function" then
                            pcall(cb, false, currentKey or currentInputType)
                        end
                    end
                    
                    function KeybindToggle:GetMode()
                        return mode
                    end
                    
                    function KeybindToggle:SetMode(newMode, silent)
                        newMode = normalizeKeybindMode(newMode) or newMode
                        if newMode == "Toggle" or newMode == "Hold" or newMode == "Always" then
                            self:Set({Mode = newMode}, silent)
                        end
                    end
                    function KeybindToggle:Set(options, silent)
                        if type(options) ~= "table" then return end
                        local newMode = normalizeKeybindMode(options.Mode) or mode
                        if newMode ~= "Always" and newMode ~= "Toggle" and newMode ~= "Hold" then return end
                        mode = newMode
                        isHolding, keybindToggleState = false, false
                        if options.Key ~= nil then self:SetKey(options.Key, true) end
                        if mode == "Always" then
                            isToggled, keybindToggleState = true, true
                        elseif options.Toggle ~= nil then
                            isToggled = options.Toggle == true
                        end
                        setupKeybindListener(true)
                        updateToggleVisual()
                        updateKeybindVisual()
                        updateKeybindTracking({key = getKeyName(currentKey, currentInputType), toggleEnabled = isToggled, active = self:Get().Active})
                        if not silent and type(cb) == "function" then
                            pcall(cb, self:Get().Active, currentKey or currentInputType)
                        end
                    end
                    
                    function KeybindToggle:Get()
                        local activeState
                        if mode == "Always" then
                            activeState = true
                        elseif mode == "Hold" then
                            activeState = isToggled and isHolding or false
                        elseif mode == "Toggle" then
                            activeState = isToggled and keybindToggleState or false
                        end
                        return {
                            Key = currentKey or currentInputType,
                            Toggle = self:GetToggle(),
                            Mode = mode,
                            KeyName = getKeyName(currentKey, currentInputType),
                            Active = activeState
                        }
                    end
                    
                    function KeybindToggle:Destroy()
                        disconnectAll()
                        if row and row.Parent then pcall(function() row:Destroy() end) end
                    end
                    
                    
                    local initialActive
                    if mode == "Always" then
                        initialActive = true
                    elseif mode == "Hold" then
                        initialActive = false
                    elseif mode == "Toggle" then
                        initialActive = keybindToggleState
                    end
                    keybindId = Library:_addKeybind(label, getKeyName(currentKey, currentInputType), "ToggleKeybind", {
                        active = initialActive,
                        toggleEnabled = isToggled,
                        showInList = true, 
                        keybindObject = KeybindToggle
                    })
                    KeybindToggle._keybindId = keybindId
                    
                    
                    KeybindToggle._configNotify = function(self)
                        if type(cb) == "function" then local state = self:Get(); cb(state.Active, state.Key) end
                    end
                    Library:_registerControl(KeybindToggle)
                    table.insert(Group._controls, KeybindToggle)
                    registerSearch(label)
                    return KeybindToggle
                end

                function Group:Add3DPreviewWidget(o)
                    o = o or {}
                    local label = tostring(o.Label or o.Name or "3D Preview")
                    local height = math.max(240, tonumber(o.Height) or 340)

                    local manualCharacterName = (type(o.CharacterName) == "string" and o.CharacterName) or ""
                    local manualCharacterPartsRaw = o.CharacterParts

                    local row = Create("Frame", {
                        BackgroundColor3 = Theme.Bg,
                        BorderSizePixel = 0,
                        Size = UDim2.new(1, 0, 0, height),
                        Position = UDim2.fromOffset(0, nextY(height)),
                        Parent = gFrame
                    }, {
                        Create("UICorner", {CornerRadius = UDim.new(0, 6)}),
                        Create("UIStroke", {Color = Theme.Stroke, Thickness = 1, Transparency = 0.35}),
                        Create("UIPadding", {PaddingLeft = UDim.new(0, 18), PaddingRight = UDim.new(0, 6), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6)})
                    })

                    local header = Create("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18), Parent = row})
                    Create("TextLabel", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), Text = label, Font = Fonts.Bold, TextSize = 13, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, Parent = header})

                    local viewportHolder = Create("Frame", {
                        BackgroundColor3 = Theme.Panel,
                        BorderSizePixel = 0,
                        Size = UDim2.new(1, 0, 1, -24),
                        Position = UDim2.fromOffset(0, 24),
                        Parent = row
                    }, {
                        Create("UICorner", {CornerRadius = UDim.new(0, 6)}),
                        Create("UIStroke", {Color = Theme.Stroke, Thickness = 1, Transparency = 0.35})
                    })

                    local viewport = Create("ViewportFrame", {
                        BackgroundColor3 = Theme.Panel,
                        BorderSizePixel = 0,
                        Size = UDim2.new(1, 0, 1, 0),
                        CurrentCamera = nil,
                        Parent = viewportHolder
                    }, {
                        Create("UICorner", {CornerRadius = UDim.new(0, 6)})
                    })

                    pcall(function()
                        viewport.Ambient = Color3.fromRGB(210, 210, 210)
                        viewport.LightColor = Color3.fromRGB(255, 255, 255)
                        viewport.LightDirection = Vector3.new(-0.35, -1, -0.25)
                    end)

                    local wm = Instance.new("WorldModel")
                    wm.Parent = viewport
                    local cam = Instance.new("Camera")
                    cam.Parent = viewport
                    viewport.CurrentCamera = cam

                    local Players = SRV("Players")
                    local RunService = SRV("RunService")
                    local LocalPlayer = Players.LocalPlayer

                    local state = {
                        yaw = 0,
                        pitch = -0.2,
                        dist = 6,
                        dragging = false,
                        lastMouse = nil,
                        autoRotate = false,
                        model = nil,
                        humanoid = nil,
                        rootPart = nil,
                        focus = Vector3.new(0, 2.5, 0),
                        _rebuildToken = 0,
                        _rebuilding = false,
                        _accessoryRefreshUsed = false,
                        _lastAccessoryCount = 0,
                        _lastBuildUsedManual = false
                    }

                    local config = {
                        NameESP = false,
                        BoxesESP = false,
                        BoxStyle = "Default",
                        HealthBar = false,
                        ArmorBar = false,
                        Skeleton = false,
                        Arrows = false,
                        ArrowColor = Theme.Accent,
                        ArrowOutlineColor = Color3.fromRGB(18, 20, 19),
                        ArrowRadius = 150,
                        BarPosition = "Left",
                        Color = Theme.Accent
                    }

                    local armorState = {
                        valueSet = false,
                        value = 0,
                        maxValue = 100,
                        valuePath = nil,
                        maxValuePath = nil,
                        valueCallback = nil,
                        _instanceMax = nil
                    }

                    local function safeRemove(obj)
                        if obj and type(obj) == "userdata" and obj.Remove then
                            pcall(function() obj:Remove() end)
                        end
                    end

                    local function newDrawing(kind)
                        local ok, obj = pcall(Drawing.new, kind)
                        if ok and obj then
                            if kind == "Text" then
                                obj.Center = true
                                obj.Outline = true
                            elseif kind == "Square" then
                                obj.Filled = false
                                obj.Thickness = 1
                            elseif kind == "Line" then
                                obj.Thickness = 1
                            end
                            obj.Visible = false
                            return obj
                        end
                        return nil
                    end

                    local drawings = {
                        box = nil,
                        boxOutline = nil,
                        corners = {},
                        cornerOutlines = {},
                        name = nil,
                        hp = nil,
                        hpOutline = nil,
                        armor = nil,
                        armorOutline = nil,
                        _arrowPool = {},
                        skeleton = {}
                    }

                    local SKELETON_BONES = {
                        {"Head", "UpperTorso"},
                        {"UpperTorso", "LowerTorso"},
                        {"UpperTorso", "LeftUpperArm"},
                        {"UpperTorso", "RightUpperArm"},
                        {"LowerTorso", "LeftUpperLeg"},
                        {"LowerTorso", "RightUpperLeg"},
                        {"LeftUpperArm", "LeftLowerArm"},
                        {"RightUpperArm", "RightLowerArm"},
                        {"LeftUpperLeg", "LeftLowerLeg"},
                        {"RightUpperLeg", "RightLowerLeg"}
                    }

                    if Drawing and Drawing.new then
                        drawings.box = newDrawing("Square")
                        drawings.boxOutline = newDrawing("Square")
                        for i = 1, 8 do
                            drawings.corners[i] = newDrawing("Line")
                            drawings.cornerOutlines[i] = newDrawing("Line")
                        end
                        drawings.name = newDrawing("Text")
                        drawings.hp = newDrawing("Square")
                        drawings.hpOutline = newDrawing("Square")
                        drawings.armor = newDrawing("Square")
                        drawings.armorOutline = newDrawing("Square")
                         
                    end

                    local function hideDrawings()
                        if drawings.box then drawings.box.Visible = false end
                        if drawings.boxOutline then drawings.boxOutline.Visible = false end
                        for i = 1, #drawings.corners do if drawings.corners[i] then drawings.corners[i].Visible = false end end
                        for i = 1, #drawings.cornerOutlines do if drawings.cornerOutlines[i] then drawings.cornerOutlines[i].Visible = false end end
                        if drawings.name then drawings.name.Visible = false end
                        if drawings.hp then drawings.hp.Visible = false end
                        if drawings.hpOutline then drawings.hpOutline.Visible = false end
                        if drawings.armor then drawings.armor.Visible = false end
                        if drawings.armorOutline then drawings.armorOutline.Visible = false end
                        for _, ap in ipairs(drawings._arrowPool) do
                            if ap.fill then ap.fill.Visible = false end
                            if ap.outline then ap.outline.Visible = false end
                        end
                        for _, ln in ipairs(drawings.skeleton) do if ln then ln.Visible = false end end
                    end

                    local function clearModel()
                        if state.model and state.model.Parent then
                            pcall(function() state.model:Destroy() end)
                        end
                        state.model = nil
                        state.humanoid = nil
                        state.rootPart = nil
                    end

                    local function countBaseParts(m)
                        if not m then return 0 end
                        local n = 0
                        for _, d in ipairs(m:GetDescendants()) do
                            if d:IsA("BasePart") then
                                n = n + 1
                            end
                        end
                        return n
                    end

                    local function countAccessories(m)
                        if not m then return 0 end
                        local n = 0
                        for _, c in ipairs(m:GetChildren()) do
                            if c:IsA("Accessory") then
                                n = n + 1
                            end
                        end
                        return n
                    end

                    local function getCharacterRoot(char)
                        if not char then return nil end
                         
                        return char:FindFirstChild("HumanoidRootPart", true)
                            or char:FindFirstChild("Root", true)
                            or char:FindFirstChild("RootPart", true)
                            or char:FindFirstChild("Torso", true)
                            or char:FindFirstChild("UpperTorso", true)
                    end

                    local function computeAabbFromParts(parts)
                        local minV = Vector3.new(math.huge, math.huge, math.huge)
                        local maxV = Vector3.new(-math.huge, -math.huge, -math.huge)
                        local any = false
                        for _, p in ipairs(parts) do
                            if p and p:IsA("BasePart") then
                                local cf = p.CFrame
                                local hs = p.Size * 0.5
                                local corners = {
                                    Vector3.new(-hs.X, -hs.Y, -hs.Z),
                                    Vector3.new(-hs.X, -hs.Y,  hs.Z),
                                    Vector3.new(-hs.X,  hs.Y, -hs.Z),
                                    Vector3.new(-hs.X,  hs.Y,  hs.Z),
                                    Vector3.new( hs.X, -hs.Y, -hs.Z),
                                    Vector3.new( hs.X, -hs.Y,  hs.Z),
                                    Vector3.new( hs.X,  hs.Y, -hs.Z),
                                    Vector3.new( hs.X,  hs.Y,  hs.Z)
                                }
                                for i = 1, 8 do
                                    local w = cf:PointToWorldSpace(corners[i])
                                    minV = Vector3.new(math.min(minV.X, w.X), math.min(minV.Y, w.Y), math.min(minV.Z, w.Z))
                                    maxV = Vector3.new(math.max(maxV.X, w.X), math.max(maxV.Y, w.Y), math.max(maxV.Z, w.Z))
                                end
                                any = true
                            end
                        end
                        if not any then
                            return nil
                        end
                        local size = (maxV - minV)
                        local center = (minV + maxV) * 0.5
                        return CFrame.new(center), size
                    end

                    local function getFramingBounds(m)
                        if not m then return nil end
                        local parts = {}
                        for _, d in ipairs(m:GetDescendants()) do
                            if d:IsA("BasePart") and d.Transparency < 1 then
                                local acc = d.FindFirstAncestorOfClass and d:FindFirstAncestorOfClass("Accessory")
                                if not acc then
                                    parts[#parts + 1] = d
                                end
                            end
                        end
                         
                        if #parts == 0 then
                            for _, d in ipairs(m:GetDescendants()) do
                                if d:IsA("BasePart") then
                                    parts[#parts + 1] = d
                                end
                            end
                        end
                        local cf, size = computeAabbFromParts(parts)
                        if cf and size then
                            return cf, size
                        end
                        local bbOk, bbCf, bbSize = pcall(function()
                            return m:GetBoundingBox()
                        end)
                        if bbOk and typeof(bbCf) == "CFrame" and typeof(bbSize) == "Vector3" then
                            return bbCf, bbSize
                        end
                        return nil
                    end

                    local function normalizeManualParts(v)
                        if v == nil then return nil end
                        if type(v) == "table" then
                            local out = {}
                            for _, it in ipairs(v) do
                                if type(it) == "string" then
                                    local s = it:gsub("^%s+", ""):gsub("%s+$", "")
                                    if s ~= "" then
                                        out[#out + 1] = s
                                    end
                                end
                            end
                            if #out > 0 then return out end
                            return nil
                        end
                        if type(v) == "string" then
                            local s = v:gsub("[()%[%]{}\"]", "")
                            local out = {}
                            for partName in string.gmatch(s, "[^,%s]+") do
                                local p = tostring(partName):gsub("^%s+", ""):gsub("%s+$", "")
                                if p ~= "" then
                                    out[#out + 1] = p
                                end
                            end
                            if #out > 0 then return out end
                        end
                        return nil
                    end

                    local manualCharacterParts = normalizeManualParts(manualCharacterPartsRaw)

                    local function isManualEnabled()
                        return (type(manualCharacterName) == "string" and manualCharacterName ~= "")
                            and (type(manualCharacterParts) == "table" and #manualCharacterParts > 0)
                    end

                    local function findManualCharacterModel()
                        if not isManualEnabled() then
                            return nil
                        end
                         
                         
                        local bestMatch, bestParts = nil, 0
                        for _, inst in ipairs(workspace:GetDescendants()) do
                            if inst.Name == manualCharacterName and inst ~= wm and inst ~= state.model then
                                local hasAll = true
                                for i = 1, #manualCharacterParts do
                                    if not inst:FindFirstChild(manualCharacterParts[i], true) then
                                        hasAll = false
                                        break
                                    end
                                end
                                if hasAll then
                                     
                                    local partCount = countBaseParts(inst)
                                    if partCount > bestParts then
                                        bestMatch = inst
                                        bestParts = partCount
                                    end
                                end
                            end
                        end
                        return bestMatch
                    end

                    local function findBestCharacterModel()
                        local manual = findManualCharacterModel()
                        if manual then
                            return manual, true
                        end
                        local char = LocalPlayer and LocalPlayer.Character
                        if char and char:IsA("Model") then
                            return char, false
                        end

                        local best, bestScore
                        bestScore = -1
                        for _, inst in ipairs(workspace:GetDescendants()) do
                            if inst:IsA("Model") and inst ~= wm and inst ~= state.model then
                                local hum = inst:FindFirstChildOfClass("Humanoid")
                                local head = inst:FindFirstChild("Head")
                                local root = getCharacterRoot(inst)
                                if hum and head and root and root:IsA("BasePart") then
                                    local score = 0
                                    if inst.Name == (LocalPlayer and LocalPlayer.Name) then score = score + 5 end
                                    score = score + math.min(20, countBaseParts(inst))
                                    score = score + math.min(10, countAccessories(inst) * 2)
                                    if score > bestScore then
                                        best = inst
                                        bestScore = score
                                    end
                                end
                            end
                        end
                        return best, false
                    end

                    local function isCharacterReady(char)
                        if not char then return false end

                        if isManualEnabled() and char.Name == manualCharacterName then
                            for i = 1, #manualCharacterParts do
                                if not char:FindFirstChild(manualCharacterParts[i], true) then
                                    return false
                                end
                            end
                            return countBaseParts(char) >= 1
                        end

                        local hum = char:FindFirstChildOfClass("Humanoid")
                        if not hum then return false end
                        local head = char:FindFirstChild("Head")
                        local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
                        local root = getCharacterRoot(char) or torso
                        if not (head and torso and root) then
                            return false
                        end
                        if countBaseParts(char) < 6 then
                            return false
                        end
                        return true
                    end

                    local function cleanupClone(clone)
                        for _, d in ipairs(clone:GetDescendants()) do
                            if d:IsA("Script") or d:IsA("LocalScript") or d:IsA("ModuleScript") then
                                pcall(function() d:Destroy() end)
                            elseif d:IsA("BasePart") then
                                d.CanCollide = false
                                d.Massless = true
                                pcall(function() d.LocalTransparencyModifier = 0 end)
                                if d.Name == "HumanoidRootPart" then
                                    d.Transparency = 1
                                elseif d.Transparency and d.Transparency >= 1 then
                                    d.Transparency = 1
                                elseif d.Transparency and d.Transparency > 0.95 then
                                    d.Transparency = 0
                                end
                                pcall(function()
                                    d.AssemblyLinearVelocity = Vector3.zero
                                    d.AssemblyAngularVelocity = Vector3.zero
                                end)
                            elseif d:IsA("Animator") then
                                 
                                pcall(function() d:Destroy() end)
                            elseif d:IsA("Motor6D") then
                                 
                                 
                                pcall(function() d.Transform = CFrame.new() end)
                            end
                        end
                    end

                    local function setAllAnchored(model, anchored)
                        for _, d in ipairs(model:GetDescendants()) do
                            if d:IsA("BasePart") then
                                d.Anchored = anchored
                            end
                        end
                    end

                    local function getPrimaryRigRoot(model)
                        if not model then return nil end
                         
                         
                         
                        return model:FindFirstChild("LowerTorso", true)
                            or model:FindFirstChild("Torso", true)
                            or model:FindFirstChild("UpperTorso", true)
                            or model:FindFirstChild("HumanoidRootPart", true)
                            or model:FindFirstChild("Root", true)
                            or model:FindFirstChild("RootPart", true)
                            or model:FindFirstChild("Head", true)
                    end

                    local function buildJointGraph(model)
                        local motorEdges = {}
                        local weldEdges = {}
                        for _, inst in ipairs(model:GetDescendants()) do
                            if (inst:IsA("Motor6D") or inst:IsA("Weld")) and inst.Part0 and inst.Part1 then
                                local p0 = inst.Part0
                                local p1 = inst.Part1
                                local target = inst:IsA("Motor6D") and motorEdges or weldEdges
                                target[p0] = target[p0] or {}
                                target[p1] = target[p1] or {}
                                table.insert(target[p0], inst)
                                table.insert(target[p1], inst)
                            end
                        end
                        return motorEdges, weldEdges
                    end

                    local function propagateFromEdges(edges, visited, initialQueue)
                        local queue = initialQueue
                        while #queue > 0 do
                            local cur = table.remove(queue, 1)
                            local list = edges[cur]
                            if list then
                                for _, joint in ipairs(list) do
                                    local p0 = joint.Part0
                                    local p1 = joint.Part1
                                    if p0 and p1 and p0:IsA("BasePart") and p1:IsA("BasePart") then
                                         
                                        if cur == p0 and not visited[p1] then
                                            visited[p1] = true
                                            pcall(function()
                                                p1.CFrame = p0.CFrame * joint.C0 * joint.C1:Inverse()
                                            end)
                                            table.insert(queue, p1)
                                        elseif cur == p1 and not visited[p0] then
                                            visited[p0] = true
                                            pcall(function()
                                                p0.CFrame = p1.CFrame * joint.C1 * joint.C0:Inverse()
                                            end)
                                            table.insert(queue, p0)
                                        end
                                    end
                                end
                            end
                        end
                    end

                    local function solvePoseFromJoints(model)
                        local root = getPrimaryRigRoot(model)
                        if not (root and root:IsA("BasePart")) then
                            return false
                        end
                        local hasJoints = false
                        for _, d in ipairs(model:GetDescendants()) do
                            if d:IsA("Motor6D") or d:IsA("Weld") then
                                hasJoints = true
                                break
                            end
                        end
                        if not hasJoints then
                             
                            setAllAnchored(model, true)
                            return true
                        end

                         
                        setAllAnchored(model, false)

                         
                        pcall(function() root.CFrame = CFrame.new(0, 0, 0) end)

                        local motorEdges, weldEdges = buildJointGraph(model)
                        local visited = {}
                        visited[root] = true

                         
                        propagateFromEdges(motorEdges, visited, { root })

                         
                        local weldQueue = {}
                        for part, _ in pairs(visited) do
                            table.insert(weldQueue, part)
                        end
                        propagateFromEdges(weldEdges, visited, weldQueue)

                         
                        setAllAnchored(model, true)
                        return true
                    end
                    local function partPath(model, inst)
                        if not (model and inst) then return nil end
                        local names = {}
                        local cur = inst
                        while cur and cur ~= model do
                            names[#names + 1] = cur.Name
                            cur = cur.Parent
                        end
                        if cur ~= model then
                            return nil
                        end
                        local out = {}
                        for i = #names, 1, -1 do
                            out[#out + 1] = names[i]
                        end
                        return table.concat(out, "/")
                    end

                    local function buildLivePartMap(sourceModel, cloneModel)
                        if not (sourceModel and cloneModel) then return nil end
                        local src = {}
                        for _, d in ipairs(sourceModel:GetDescendants()) do
                            if d:IsA("BasePart") then
                                local p = partPath(sourceModel, d)
                                if p then
                                    src[p] = d
                                end
                            end
                        end

                        local map = {}
                        for _, d in ipairs(cloneModel:GetDescendants()) do
                            if d:IsA("BasePart") then
                                local p = partPath(cloneModel, d)
                                local s = p and src[p]
                                if s then
                                    map[#map + 1] = { src = s, dst = d, path = p }
                                end
                            end
                        end
                        if #map == 0 then
                            return nil
                        end
                        return map
                    end

                    local function getModelRootPart(model)
                        if not model then return nil end
                        return getCharacterRoot(model)
                            or model:FindFirstChild("LowerTorso", true)
                            or model:FindFirstChild("Torso", true)
                            or model:FindFirstChild("UpperTorso", true)
                            or model:FindFirstChild("Head", true)
                    end

                    local function buildNeutralMotorDefaultsForRig(rigType)
                        if not (LocalPlayer and Players and typeof(rigType) == "EnumItem") then
                            return nil
                        end
                        if state._neutralMotorDefaults
                            and state._neutralMotorDefaultsRigType == rigType
                            and state._neutralMotorDefaultsUserId == (LocalPlayer.UserId)
                        then
                            return state._neutralMotorDefaults
                        end

                        local desc
                        local okDesc, d = pcall(function()
                            return Players:GetHumanoidDescriptionFromUserId(LocalPlayer.UserId)
                        end)
                        if okDesc and d then
                            desc = d
                        end
                        if not desc then
                            return nil
                        end

                        local okModel, neutral = pcall(function()
                            return Players:CreateHumanoidModelFromDescription(desc, rigType)
                        end)
                        if not okModel or not neutral then
                            return nil
                        end

                        local defaults = {}
                        for _, inst in ipairs(neutral:GetDescendants()) do
                            if inst:IsA("Motor6D") and inst.Part0 and inst.Part1 then
                                 
                                local key = tostring(inst.Name)
                                    .. "|" .. tostring(inst.Part0.Name)
                                    .. "|" .. tostring(inst.Part1.Name)
                                defaults[key] = { C0 = inst.C0, C1 = inst.C1 }
                            end
                        end

                        pcall(function() neutral:Destroy() end)

                        state._neutralMotorDefaults = defaults
                        state._neutralMotorDefaultsRigType = rigType
                        state._neutralMotorDefaultsUserId = LocalPlayer.UserId
                        return defaults
                    end

                    local function applyNeutralMotorDefaults(clone, defaults)
                        if not (clone and defaults) then return end
                        for _, inst in ipairs(clone:GetDescendants()) do
                            if inst:IsA("Motor6D") and inst.Part0 and inst.Part1 then
                                local key = tostring(inst.Name)
                                    .. "|" .. tostring(inst.Part0.Name)
                                    .. "|" .. tostring(inst.Part1.Name)
                                local def = defaults[key]
                                if def then
                                    pcall(function()
                                        inst.Transform = CFrame.new()
                                        inst.C0 = def.C0
                                        inst.C1 = def.C1
                                    end)
                                end
                            end
                        end
                    end

                    local function rebuild()
                        if not LocalPlayer then return false end
                        local char, usedManual = findBestCharacterModel()
                        if not isCharacterReady(char) then return false end

                        local function rigTypeFromCharacter()
                            local hum = char:FindFirstChildOfClass("Humanoid")
                            if hum and hum.RigType then return hum.RigType end
                            return Enum.HumanoidRigType.R15
                        end

                        local clone
                        local wasManualPartClone = false

                         
                        do
                            local old
                            pcall(function() old = char.Archivable end)
                            pcall(function() char.Archivable = true end)
                            local ok, out = pcall(function() return char:Clone() end)
                            pcall(function() char.Archivable = old end)
                            if ok and out then
                                 
                                if not out:IsA("Model") then
                                    local wrapper = Instance.new("Model")
                                    wrapper.Name = out.Name
                                    out.Parent = wrapper
                                    clone = wrapper
                                else
                                    clone = out
                                end
                            end
                        end

                         
                        if (not clone) and usedManual then
                            local newModel = Instance.new("Model")
                            newModel.Name = char.Name
                            local anyPart = false

                             
                            local srcParts = {}
                            for _, d in ipairs(char:GetDescendants()) do
                                if d:IsA("BasePart") then
                                    srcParts[#srcParts + 1] = d
                                end
                            end
                             
                            if char:IsA("BasePart") then
                                srcParts[#srcParts + 1] = char
                            end

                            for _, d in ipairs(srcParts) do
                                local partClone
                                 
                                pcall(function() d.Archivable = true end)
                                local ok2, pc = pcall(function() return d:Clone() end)
                                if ok2 and pc then
                                    partClone = pc
                                else
                                     
                                    local okNew, newP = pcall(function()
                                        local cn = d.ClassName
                                        local np
                                        if cn == "MeshPart" then
                                            np = Instance.new("MeshPart")
                                            pcall(function() np.MeshId = d.MeshId end)
                                            pcall(function() np.TextureID = d.TextureID end)
                                        elseif cn == "UnionOperation" then
                                            np = Instance.new("Part")
                                        else
                                            np = Instance.new("Part")
                                        end
                                        np.Name = d.Name
                                        np.Size = d.Size
                                        np.CFrame = d.CFrame
                                        pcall(function() np.Color = d.Color end)
                                        pcall(function() np.Material = d.Material end)
                                        pcall(function() np.Transparency = d.Transparency end)
                                        np.CanCollide = false
                                        np.Anchored = true
                                        return np
                                    end)
                                    if okNew and newP then
                                        partClone = newP
                                    end
                                end
                                if partClone then
                                    partClone.Parent = newModel
                                    anyPart = true
                                end
                            end

                             
                            if anyPart then
                                local srcVisuals = {}
                                for _, d in ipairs(char:GetDescendants()) do
                                    if d:IsA("SpecialMesh") or d:IsA("SurfaceAppearance") or d:IsA("Decal") or d:IsA("Texture") then
                                        srcVisuals[#srcVisuals + 1] = d
                                    end
                                end
                                for _, d in ipairs(srcVisuals) do
                                    local parentPart = d.Parent
                                    if parentPart and parentPart:IsA("BasePart") then
                                        local target = newModel:FindFirstChild(parentPart.Name)
                                        if target then
                                            pcall(function()
                                                pcall(function() d.Archivable = true end)
                                                local okC, dc = pcall(function() return d:Clone() end)
                                                if okC and dc then dc.Parent = target end
                                            end)
                                        end
                                    end
                                end
                                clone = newModel
                                wasManualPartClone = true
                            else
                                pcall(function() newModel:Destroy() end)
                            end
                        end

                         
                        if (not clone) and (not usedManual) then
                            local desc
                            local okApplied, applied = pcall(function()
                                local hum = char:FindFirstChildOfClass("Humanoid")
                                return hum and hum.GetAppliedDescription and hum:GetAppliedDescription() or nil
                            end)
                            if okApplied and applied then
                                desc = applied
                            else
                                local okDesc, d = pcall(function()
                                    return Players:GetHumanoidDescriptionFromUserId(LocalPlayer.UserId)
                                end)
                                if okDesc and d then
                                    desc = d
                                end
                            end

                            if desc then
                                local okModel, mdl = pcall(function()
                                    return Players:CreateHumanoidModelFromDescription(desc, rigTypeFromCharacter())
                                end)
                                if okModel and mdl then
                                    clone = mdl
                                end
                            end
                        end

                        if not clone then return false end

                         
                        local function translateAllParts(model, offset)
                            for _, d in ipairs(model:GetDescendants()) do
                                if d:IsA("BasePart") then
                                    pcall(function() d.CFrame = d.CFrame + offset end)
                                end
                            end
                            if model:IsA("BasePart") then
                                pcall(function() model.CFrame = model.CFrame + offset end)
                            end
                        end

                        local function rotateAllParts(model, center, rotation)
                            for _, d in ipairs(model:GetDescendants()) do
                                if d:IsA("BasePart") then
                                    pcall(function()
                                        local rel = d.CFrame.Position - center
                                        local newPos = rotation * rel + center
                                        d.CFrame = CFrame.new(newPos) * (rotation * d.CFrame.Rotation)
                                    end)
                                end
                            end
                        end

                         
                        do
                            local pp = getCharacterRoot(clone) or clone:FindFirstChild("Head", true)
                            if pp and pp:IsA("BasePart") then
                                pcall(function() clone.PrimaryPart = pp end)
                            end
                        end

                         
                        cleanupClone(clone)

                         
                         
                        pcall(function()
                            solvePoseFromJoints(clone)
                        end)

                         
                         
                        setAllAnchored(clone, true)

                         
                        state._liveSource = char
                        state._liveMap = buildLivePartMap(char, clone)
                        clone.Parent = wm

                         
                         
                        local extraDown = 0.1

                         
                        do
                             
                             
                            local sumPos = Vector3.zero
                            local partCount = 0
                            for _, d in ipairs(clone:GetDescendants()) do
                                if d:IsA("BasePart") then
                                    sumPos = sumPos + d.CFrame.Position
                                    partCount = partCount + 1
                                end
                            end
                            if partCount > 0 then
                                translateAllParts(clone, -(sumPos / partCount))
                            end

                             
                            local cf0, size0 = getFramingBounds(clone)
                            if cf0 and size0 then
                                local bottomY = cf0.Position.Y - (size0.Y * 0.5)
                                extraDown = math.clamp(size0.Y * 0.045, 0.06, 0.7)
                                local offset = Vector3.new(-cf0.Position.X, -bottomY - extraDown, -cf0.Position.Z)
                                translateAllParts(clone, offset)
                            end
                        end

                         
                        pcall(function()
                            local rp = getCharacterRoot(clone) or clone:FindFirstChild("Head", true)
                            if rp and rp:IsA("BasePart") then
                                local lv = rp.CFrame.LookVector
                                local yaw0 = math.atan2(lv.X, -lv.Z)
                                local cf0 = getFramingBounds(clone)
                                local center = cf0 and cf0.Position or Vector3.zero
                                rotateAllParts(clone, center, CFrame.Angles(0, -yaw0, 0))
                            end
                        end)

                         
                        do
                            local cf1, size1 = getFramingBounds(clone)
                            if cf1 and size1 then
                                local bottomY = cf1.Position.Y - (size1.Y * 0.5)
                                local offset = Vector3.new(-cf1.Position.X, -bottomY - extraDown, -cf1.Position.Z)
                                translateAllParts(clone, offset)
                            end
                        end

                         
                         
                        do
                            local safeCheck = getFramingBounds(clone)
                            if safeCheck and safeCheck.Position.Magnitude > 50 then
                                local sumP = Vector3.zero
                                local cnt = 0
                                for _, d in ipairs(clone:GetDescendants()) do
                                    if d:IsA("BasePart") then
                                        sumP = sumP + d.CFrame.Position
                                        cnt = cnt + 1
                                    end
                                end
                                if cnt > 0 then
                                    translateAllParts(clone, -(sumP / cnt))
                                end
                            end
                        end
                        local prevModel = state.model
                        state.model = clone
                        state.humanoid = clone:FindFirstChildOfClass("Humanoid")
                        state.rootPart = getCharacterRoot(clone) or clone:FindFirstChild("Head", true)
                        state._lastBuildUsedManual = (usedManual == true)
                        if not usedManual then
                            state._lastAccessoryCount = countAccessories(char)
                        end
                        if prevModel and prevModel ~= clone and prevModel.Parent then
                            pcall(function() prevModel:Destroy() end)
                        end

                         
                        state.yaw = -math.pi * 0.5
                        state.pitch = -0.15

                        local cf, size = getFramingBounds(clone)
                        if cf and size then
                            local radius = math.max(size.X, size.Y, size.Z) * 0.5
                             
                            state.dist = math.clamp(radius * 2.35, 4.5, 14)
                            state.baseDist = state.dist
                             
                            state.focus = Vector3.new(0, size.Y * 0.50, 0)
                        else
                            state.dist = 10
                            state.baseDist = 10
                            state.focus = Vector3.new(0, 2.5, 0)
                        end

                        return true
                    end

                    local function scheduleRebuild()
                        if state._rebuilding then
                            return
                        end
                        state._rebuilding = true
                        state._rebuildToken = (state._rebuildToken or 0) + 1
                        local token = state._rebuildToken

                        task.spawn(function()
                            local attempts = 0
                            while attempts < 30 do
                                if token ~= state._rebuildToken then
                                    break
                                end
                                attempts = attempts + 1
                                local char = findBestCharacterModel()
                                if isCharacterReady(char) then
                                    local ok = rebuild()
                                    if ok then
                                        if (not state._accessoryRefreshUsed) and (not state._lastBuildUsedManual) then
                                            task.delay(0.8, function()
                                                if token ~= state._rebuildToken then return end
                                                if not state.model or not state.model.Parent then return end
                                                local live = findBestCharacterModel()
                                                if not isCharacterReady(live) then return end
                                                local liveAcc = countAccessories(live)
                                                local previewAcc = countAccessories(state.model)
                                                if liveAcc > previewAcc then
                                                    state._accessoryRefreshUsed = true
                                                    state._rebuilding = false
                                                    scheduleRebuild()
                                                end
                                            end)
                                        end
                                        break
                                    end
                                end
                                task.wait(0.15)
                            end
                            if token == state._rebuildToken then
                                state._rebuilding = false
                            end
                        end)
                    end

                    local function isMouseInside()
                        if not viewport or not viewport.Parent then return false end
                        local m = UserInputService:GetMouseLocation()
                        local pos = viewport.AbsolutePosition
                        local sz = viewport.AbsoluteSize
                        return m.X >= pos.X and m.X <= pos.X + sz.X and m.Y >= pos.Y and m.Y <= pos.Y + sz.Y
                    end

                    Library:_connect(viewport.InputBegan, function(input)
                        if input.UserInputType == Enum.UserInputType.MouseButton1 and isMouseInside() then
                            state.dragging = true
                            local m = UserInputService:GetMouseLocation()
                            state.lastMouse = Vector2.new(m.X, m.Y)
                        end
                    end)

                    Library:_connect(UserInputService.InputEnded, function(input)
                        if input.UserInputType == Enum.UserInputType.MouseButton1 then
                            state.dragging = false
                            state.lastMouse = nil
                        end
                    end)

                    Library:_connect(UserInputService.InputChanged, function(input)
                        if input.UserInputType == Enum.UserInputType.MouseWheel and isMouseInside() then
                            local delta = input.Position.Z
                            if delta ~= 0 then
                                state.baseDist = math.clamp((state.baseDist or state.dist) - delta * 0.8, 2.5, 22)
                                state.dist = state.baseDist
                            end
                        end
                        if not state.dragging then return end
                        if input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
                        local m = UserInputService:GetMouseLocation()
                        local cur = Vector2.new(m.X, m.Y)
                        if state.lastMouse then
                            local d = cur - state.lastMouse
                            state.yaw = state.yaw + d.X * 0.01
                            state.pitch = math.clamp(state.pitch + d.Y * 0.01, -1.35, 1.2)
                        end
                        state.lastMouse = cur
                    end)

                    local function ensureSkeletonLine(idx)
                        if not (Drawing and Drawing.new) then return nil end
                        local ln = drawings.skeleton[idx]
                        if not ln then
                            ln = newDrawing("Line")
                            drawings.skeleton[idx] = ln
                        end
                        return ln
                    end

                    local function projectPoint(worldPos, viewportSize)
                        local rel = cam.CFrame:PointToObjectSpace(worldPos)
                        local z = -rel.Z
                        if z <= 0.01 then
                            return nil
                        end
                        local fov = math.rad(cam.FieldOfView)
                        local scale = (viewportSize.Y * 0.5) / math.tan(fov * 0.5)
                        local x = (rel.X * scale) / z + (viewportSize.X * 0.5)
                        local y = (-rel.Y * scale) / z + (viewportSize.Y * 0.5)
                        return Vector2.new(x, y), z
                    end

                    local function isGuiChainVisible(obj)
                        local cur = obj
                        while cur do
                            if cur:IsA("GuiObject") then
                                if cur.Visible == false then
                                    return false
                                end
                            end
                            cur = cur.Parent
                        end
                        return true
                    end

                    Library:_connect(RunService.RenderStepped, function(dt)
                        if not viewport or not viewport.Parent then hideDrawings(); return end
                        if Library and Library._rootFrame and (Library._rootFrame.Visible == false) then hideDrawings(); return end
                        if not isGuiChainVisible(viewport) then hideDrawings(); return end
                        local absSize = viewport.AbsoluteSize
                        if absSize.X < 20 or absSize.Y < 20 then hideDrawings(); return end

                        local vpAbsPos = viewport.AbsolutePosition
                        local vpAbsSize = viewport.AbsoluteSize
                        local screenSize = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
                        if vpAbsPos.X + vpAbsSize.X < 0 or vpAbsPos.Y + vpAbsSize.Y < 0 or vpAbsPos.X > screenSize.X or vpAbsPos.Y > screenSize.Y then
                            hideDrawings(); return
                        end

                        if not state.model or not state.model.Parent then
                            scheduleRebuild()
                        end
                        if not state.model then hideDrawings(); return end

                         
                         
                        do
                            local srcModel = state._liveSource
                            local map = state._liveMap
                            if srcModel and map and srcModel.Parent and state.model and state.model.Parent then
                                local srcRoot = getModelRootPart(srcModel)
                                local dstRoot = getModelRootPart(state.model)
                                if srcRoot and dstRoot and srcRoot:IsA("BasePart") and dstRoot:IsA("BasePart") then
                                    local ragdolled = false
                                    local maxRelDist = 0
                                    for i = 1, math.min(#map, 5) do
                                        local pair = map[i]
                                        local s = pair and pair.src
                                        if s and s.Parent and s:IsA("BasePart") then
                                            pcall(function()
                                                local rel = srcRoot.CFrame:ToObjectSpace(s.CFrame)
                                                local d = rel.Position.Magnitude
                                                if d > maxRelDist then maxRelDist = d end
                                            end)
                                        end
                                    end
                                    if maxRelDist > 15 then ragdolled = true end
                                    if not ragdolled then
                                        for i = 1, #map do
                                            local pair = map[i]
                                            local s = pair and pair.src
                                            local d = pair and pair.dst
                                            if s and d and s.Parent and d.Parent and d ~= dstRoot then
                                                local ok = pcall(function()
                                                    local rel = srcRoot.CFrame:ToObjectSpace(s.CFrame)
                                                    d.CFrame = dstRoot.CFrame * rel
                                                end)
                                                if not ok then
                                                end
                                            end
                                        end
                                    end
                                end
                            end
                        end

                        if state.autoRotate and not state.dragging then
                            local dtt = (typeof(dt) == "number" and dt) or (1/60)
                            state.yaw = state.yaw + dtt * 0.85
                        end

                        local realChar = LocalPlayer and LocalPlayer.Character
                        local realHum = realChar and realChar:FindFirstChildOfClass("Humanoid")
                        if state.humanoid and realHum then
                            pcall(function()
                                state.humanoid.MaxHealth = realHum.MaxHealth
                                state.humanoid.Health = realHum.Health
                            end)
                        end

                        local absPos = viewport.AbsolutePosition
                        local insetY = 0
                        pcall(function() insetY = SRV("GuiService"):GetGuiInset().Y end)
                        local drawBase = Vector2.new(absPos.X, absPos.Y + insetY)

                         
                        local vpLeft = drawBase.X
                        local vpTop = drawBase.Y
                        local vpRight = drawBase.X + absSize.X
                        local vpBottom = drawBase.Y + absSize.Y
                        pcall(function()
                            if Library._rootFrame then
                                local rfPos = Library._rootFrame.AbsolutePosition
                                local rfSize = Library._rootFrame.AbsoluteSize
                                local rfLeft = rfPos.X
                                local rfTop = rfPos.Y + insetY
                                local rfRight = rfPos.X + rfSize.X
                                local rfBottom = rfPos.Y + rfSize.Y + insetY
                                vpLeft = math.max(vpLeft, rfLeft)
                                vpTop = math.max(vpTop, rfTop)
                                vpRight = math.min(vpRight, rfRight)
                                vpBottom = math.min(vpBottom, rfBottom)
                            end
                        end)
                        if vpRight <= vpLeft or vpBottom <= vpTop then
                            hideDrawings(); return
                        end

                         
                        local baseDist = state.baseDist or state.dist
                        local useDist = baseDist

                        local function computeDrawRect(dist)
                            local focus = state.focus
                            local cx2 = math.cos(state.pitch)
                            local sx2 = math.sin(state.pitch)
                            local cy2 = math.cos(state.yaw)
                            local sy2 = math.sin(state.yaw)
                            local off = Vector3.new(dist * cy2 * cx2, dist * sx2, dist * sy2 * cx2)
                            cam.CFrame = CFrame.new(focus + off, focus)

                            local cf2, size2 = getFramingBounds(state.model)
                            if not cf2 or not size2 then return nil end
                            local c2d, zC = projectPoint(cf2.Position, absSize)
                            if not c2d or not zC then return nil end

                            local fv = math.rad(cam.FieldOfView)
                            local sc = (absSize.Y * 0.5) / math.tan(fv * 0.5)
                            local pps = sc / math.max(0.01, zC)

                            local dh = math.max(2, (size2.Y * pps) * 1.22)
                            local dw = math.max(2, (math.max(size2.X, size2.Z) * pps) * 1.08)
                            dw = math.max(dw, dh * 0.35)

                            local dx = drawBase.X + c2d.X - (dw * 0.5)
                            local dy = drawBase.Y + c2d.Y - (dh * 0.5)

                             
                            local espTop = dy - 25
                            local espBottom = dy + dh + 12
                            local espLeft = dx - 14
                            local espRight = dx + dw + 14


                            return espLeft, espTop, espRight, espBottom, dx, dy, dw, dh, c2d, zC, cf2, size2
                        end

                        local dr = {computeDrawRect(baseDist)}
                        if not dr[1] then hideDrawings(); return end

                        local espL, espT, espR, espB = dr[1], dr[2], dr[3], dr[4]
                        local visW = vpRight - vpLeft
                        local visH = vpBottom - vpTop
                        local espW = espR - espL
                        local espH = espB - espT

                        if espW > visW or espH > visH then
                            local ratio = math.max(espW / math.max(visW, 1), espH / math.max(visH, 1))
                            useDist = math.min(baseDist * ratio, 30)
                            dr = {computeDrawRect(useDist)}
                            if not dr[1] then hideDrawings(); return end
                        end

                        state.dist = useDist

                        local focus = state.focus
                        local cx = math.cos(state.pitch)
                        local sx = math.sin(state.pitch)
                        local cy = math.cos(state.yaw)
                        local sy = math.sin(state.yaw)
                        local offset = Vector3.new(useDist * cy * cx, useDist * sx, useDist * sy * cx)
                        cam.CFrame = CFrame.new(focus + offset, focus)

                        if not (Drawing and Drawing.new) then return end
                        if not (config.NameESP or config.BoxesESP or config.HealthBar or config.ArmorBar or config.Skeleton) then hideDrawings(); return end

                        local cf, size = dr[11], dr[12]
                        if not cf or not size then hideDrawings(); return end
                        local center2d, zCenter = dr[9], dr[10]
                        if not center2d or not zCenter then hideDrawings(); return end

                        local fov = math.rad(cam.FieldOfView)
                        local scale = (absSize.Y * 0.5) / math.tan(fov * 0.5)
                        local pixelsPerStud = scale / math.max(0.01, zCenter)

                        local pad = 1.22
                        local h = math.max(2, (size.Y * pixelsPerStud) * pad)
                        local w = math.max(2, (math.max(size.X, size.Z) * pixelsPerStud) * 1.08)
                        w = math.max(w, h * 0.35)

                        local x = drawBase.X + center2d.X - (w * 0.5)
                        local y = drawBase.Y + center2d.Y - (h * 0.5)

                        local function clampVal(v, lo, hi) return math.max(lo, math.min(hi, v)) end

                        local function setSquare(sq, sx, sy, sw, sh, col, filled, thick, zidx)
                            local l = clampVal(sx, vpLeft, vpRight)
                            local t = clampVal(sy, vpTop, vpBottom)
                            local r = clampVal(sx + sw, vpLeft, vpRight)
                            local b = clampVal(sy + sh, vpTop, vpBottom)
                            local cw = math.max(r - l, 1)
                            local ch = math.max(b - t, 1)
                            sq.Visible = true
                            sq.Color = col
                            sq.Filled = filled
                            sq.Thickness = thick
                            sq.Size = Vector2.new(cw, ch)
                            sq.Position = Vector2.new(l, t)
                            pcall(function() sq.ZIndex = zidx end)
                        end

                        local function setLine(ln, x1, y1, x2, y2, col, thick, zidx)
                            ln.From = Vector2.new(clampVal(x1, vpLeft, vpRight), clampVal(y1, vpTop, vpBottom))
                            ln.To = Vector2.new(clampVal(x2, vpLeft, vpRight), clampVal(y2, vpTop, vpBottom))
                            ln.Color = col
                            ln.Thickness = thick
                            ln.Visible = true
                            pcall(function() ln.ZIndex = zidx end)
                        end

                        local function hideCorners()
                            for i = 1, #drawings.corners do if drawings.corners[i] then drawings.corners[i].Visible = false end end
                            for i = 1, #drawings.cornerOutlines do if drawings.cornerOutlines[i] then drawings.cornerOutlines[i].Visible = false end end
                        end

                        local function hideDefaultBox()
                            if drawings.box then drawings.box.Visible = false end
                            if drawings.boxOutline then drawings.boxOutline.Visible = false end
                        end

                        if config.BoxesESP then
                            if config.BoxStyle == "Corners" and #drawings.corners >= 8 then
                                hideDefaultBox()
                                local cornerLen = math.max(4, math.min(w, h) * 0.25)
                                 
                                setLine(drawings.cornerOutlines[1], x, y, x + cornerLen, y, Color3.fromRGB(0,0,0), 3, 1)
                                setLine(drawings.cornerOutlines[2], x, y, x, y + cornerLen, Color3.fromRGB(0,0,0), 3, 1)
                                setLine(drawings.corners[1], x, y, x + cornerLen, y, config.Color, 1, 69)
                                setLine(drawings.corners[2], x, y, x, y + cornerLen, config.Color, 1, 69)
                                 
                                setLine(drawings.cornerOutlines[3], x + w, y, x + w - cornerLen, y, Color3.fromRGB(0,0,0), 3, 1)
                                setLine(drawings.cornerOutlines[4], x + w, y, x + w, y + cornerLen, Color3.fromRGB(0,0,0), 3, 1)
                                setLine(drawings.corners[3], x + w, y, x + w - cornerLen, y, config.Color, 1, 69)
                                setLine(drawings.corners[4], x + w, y, x + w, y + cornerLen, config.Color, 1, 69)
                                 
                                setLine(drawings.cornerOutlines[5], x, y + h, x + cornerLen, y + h, Color3.fromRGB(0,0,0), 3, 1)
                                setLine(drawings.cornerOutlines[6], x, y + h, x, y + h - cornerLen, Color3.fromRGB(0,0,0), 3, 1)
                                setLine(drawings.corners[5], x, y + h, x + cornerLen, y + h, config.Color, 1, 69)
                                setLine(drawings.corners[6], x, y + h, x, y + h - cornerLen, config.Color, 1, 69)
                                 
                                setLine(drawings.cornerOutlines[7], x + w, y + h, x + w - cornerLen, y + h, Color3.fromRGB(0,0,0), 3, 1)
                                setLine(drawings.cornerOutlines[8], x + w, y + h, x + w, y + h - cornerLen, Color3.fromRGB(0,0,0), 3, 1)
                                setLine(drawings.corners[7], x + w, y + h, x + w - cornerLen, y + h, config.Color, 1, 69)
                                setLine(drawings.corners[8], x + w, y + h, x + w, y + h - cornerLen, config.Color, 1, 69)
                            elseif drawings.box and drawings.boxOutline then
                                hideCorners()
                                setSquare(drawings.boxOutline, x - 1, y - 1, w + 2, h + 2, Color3.fromRGB(0, 0, 0), false, 3, 1)
                                setSquare(drawings.box, x, y, w, h, config.Color, false, 1, 69)
                            end
                        else
                            hideDefaultBox()
                            hideCorners()
                        end

                        if config.NameESP and drawings.name then
                            local nameX = clampVal(x + (w * 0.5), vpLeft, vpRight)
                            local nameY = clampVal(y - (15 + 8), vpTop, vpBottom - 15)
                            drawings.name.Visible = true
                            drawings.name.Text = (state._lastBuildUsedManual and manualCharacterName)
                                or (LocalPlayer and LocalPlayer.Name)
                                or "LocalPlayer"
                            drawings.name.Color = config.Color
                            drawings.name.Outline = true
                            pcall(function() drawings.name.OutlineColor = Color3.fromRGB(0, 0, 0) end)
                            drawings.name.Font = 2
                            drawings.name.Size = 15
                            drawings.name.Position = Vector2.new(nameX, nameY)
                        else
                            if drawings.name then drawings.name.Visible = false end
                        end

                        if config.HealthBar and drawings.hp and drawings.hpOutline then
                            local hpPerc = 1
                            if state.humanoid then
                                hpPerc = math.clamp(state.humanoid.Health / math.max(state.humanoid.MaxHealth, 1), 0, 1)
                            end
                            local hpColor = Color3.fromRGB(255, 0, 0):Lerp(Color3.fromRGB(0, 255, 0), hpPerc)
                            local bp = config.BarPosition
                            if bp == "Right" then
                                local hpH = math.max(1, math.floor((h - 2) * hpPerc))
                                setSquare(drawings.hpOutline, x + w + 3, y, 3, h, Color3.fromRGB(0, 0, 0), true, 1, 1)
                                setSquare(drawings.hp, x + w + 4, y + (h - hpH), 1, hpH, hpColor, true, 1, 69)
                            elseif bp == "Bottom" then
                                local hpW = math.max(1, math.floor((w - 2) * hpPerc))
                                setSquare(drawings.hpOutline, x, y + h + 3, w, 3, Color3.fromRGB(0, 0, 0), true, 1, 1)
                                setSquare(drawings.hp, x + 1, y + h + 4, hpW, 1, hpColor, true, 1, 69)
                            else
                                local hpH = math.max(1, math.floor((h - 2) * hpPerc))
                                setSquare(drawings.hpOutline, x - 6, y, 3, h, Color3.fromRGB(0, 0, 0), true, 1, 1)
                                setSquare(drawings.hp, x - 5, y + (h - hpH), 1, hpH, hpColor, true, 1, 69)
                            end
                        else
                            if drawings.hp then drawings.hp.Visible = false end
                            if drawings.hpOutline then drawings.hpOutline.Visible = false end
                        end

                        if config.ArmorBar and drawings.armor and drawings.armorOutline then
                            local armorPerc = 0
                            if armorState.valueCallback and type(armorState.valueCallback) == "function" then
                                local okCb, cbVal, cbMax = pcall(armorState.valueCallback)
                                if okCb then
                                    local av = tonumber(cbVal) or 0
                                    local am = tonumber(cbMax) or 100
                                    armorPerc = math.clamp(av / math.max(am, 1), 0, 1)
                                end
                            elseif armorState.valuePath and type(armorState.valuePath) == "string" and armorState.valuePath ~= "" then
                                local okPath, pathVal = pcall(function()
                                    local obj = game
                                    for seg in string.gmatch(armorState.valuePath, "[^%.]+") do
                                        obj = obj[seg]
                                    end
                                    return tonumber(obj.Value or obj)
                                end)
                                local maxVal = 100
                                if armorState.maxValuePath and type(armorState.maxValuePath) == "string" and armorState.maxValuePath ~= "" then
                                    local okM, mVal = pcall(function()
                                        local obj = game
                                        for seg in string.gmatch(armorState.maxValuePath, "[^%.]+") do
                                            obj = obj[seg]
                                        end
                                        return tonumber(obj.Value or obj)
                                    end)
                                    if okM and mVal then maxVal = mVal end
                                end
                                if okPath and pathVal then
                                    armorPerc = math.clamp(pathVal / math.max(maxVal, 1), 0, 1)
                                end
                            elseif armorState.valueSet then
                                local av = tonumber(armorState.value) or 0
                                local am = tonumber(armorState.maxValue) or 100
                                armorPerc = math.clamp(av / math.max(am, 1), 0, 1)
                            else
                                local armorFlag = Library.Flags and Library.Flags["ArmorBarValue"]
                                local armorMaxFlag = Library.Flags and Library.Flags["ArmorBarMaxValue"]
                                if armorFlag ~= nil then
                                    local av = tonumber(armorFlag) or 0
                                    local am = tonumber(armorMaxFlag) or 100
                                    armorPerc = math.clamp(av / math.max(am, 1), 0, 1)
                                end
                            end

                            local armorColor = Color3.fromRGB(70, 150, 255):Lerp(Color3.fromRGB(30, 90, 200), 1 - armorPerc)
                            local bp = config.BarPosition
                            if bp == "Right" then
                                local armorBarX = x + w + 3 + 6
                                local armorH = math.max(1, math.floor((h - 2) * armorPerc))
                                setSquare(drawings.armorOutline, armorBarX, y, 3, h, Color3.fromRGB(0, 0, 0), true, 1, 1)
                                setSquare(drawings.armor, armorBarX + 1, y + (h - armorH), 1, armorH, armorColor, true, 1, 69)
                            elseif bp == "Bottom" then
                                local armorBarY = y + h + 3 + 6
                                local armorW = math.max(1, math.floor((w - 2) * armorPerc))
                                setSquare(drawings.armorOutline, x, armorBarY, w, 3, Color3.fromRGB(0, 0, 0), true, 1, 1)
                                setSquare(drawings.armor, x + 1, armorBarY + 1, armorW, 1, armorColor, true, 1, 69)
                            else
                                local armorBarX = x - 12
                                local armorH = math.max(1, math.floor((h - 2) * armorPerc))
                                setSquare(drawings.armorOutline, armorBarX, y, 3, h, Color3.fromRGB(0, 0, 0), true, 1, 1)
                                setSquare(drawings.armor, armorBarX + 1, y + (h - armorH), 1, armorH, armorColor, true, 1, 69)
                            end
                        else
                            if drawings.armor then drawings.armor.Visible = false end
                            if drawings.armorOutline then drawings.armorOutline.Visible = false end
                        end

                        if config.Skeleton then
                            for idx, bone in ipairs(SKELETON_BONES) do
                                local p1 = state.model:FindFirstChild(bone[1])
                                local p2 = state.model:FindFirstChild(bone[2])
                                local ln = ensureSkeletonLine(idx)
                                if ln and p1 and p2 and p1:IsA("BasePart") and p2:IsA("BasePart") then
                                    local s1 = projectPoint(p1.Position, absSize)
                                    local s2 = projectPoint(p2.Position, absSize)
                                    if s1 and s2 then
                                        ln.Visible = true
                                        ln.From = Vector2.new(
                                            clampVal(drawBase.X + s1.X, vpLeft, vpRight),
                                            clampVal(drawBase.Y + s1.Y, vpTop, vpBottom)
                                        )
                                        ln.To = Vector2.new(
                                            clampVal(drawBase.X + s2.X, vpLeft, vpRight),
                                            clampVal(drawBase.Y + s2.Y, vpTop, vpBottom)
                                        )
                                        ln.Thickness = 2
                                        ln.Color = config.Color
                                    else
                                        ln.Visible = false
                                    end
                                elseif ln then
                                    ln.Visible = false
                                end
                            end
                        else
                            for _, ln in ipairs(drawings.skeleton) do if ln then ln.Visible = false end end
                        end

                         
                        if config.Arrows then
                            local gameCam = workspace.CurrentCamera
                            local screenSz = gameCam and gameCam.ViewportSize or Vector2.new(1920, 1080)
                            local scx = screenSz.X * 0.5
                            local scy = screenSz.Y * 0.5
                            local radius = config.ArrowRadius
                            local arrowH = 16
                            local arrowW = 10
                            local oScale = 1.45

                            local playerList = Players:GetPlayers()
                            local arrowIdx = 0

                            for _, plr in ipairs(playerList) do
                                if plr ~= LocalPlayer then
                                    local char = plr.Character
                                    local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso"))
                                    if root and root:IsA("BasePart") and gameCam then
                                        local worldPos = root.Position
                                        local screenPos, onScreen = gameCam:WorldToViewportPoint(worldPos)
                                        local sx, sy = screenPos.X, screenPos.Y

                                         
                                        local dx = sx - scx
                                        local dy = sy - scy
                                        local mag = math.sqrt(dx * dx + dy * dy)
                                        if mag < 1 then dx = 0; dy = -1; mag = 1 end
                                        local nx = dx / mag
                                        local ny = dy / mag

                                         
                                        local margin = 60
                                        local isOff = (not onScreen) or sx < margin or sx > screenSz.X - margin or sy < margin or sy > screenSz.Y - margin

                                        if screenPos.Z < 0 then
                                             
                                            nx = -nx
                                            ny = -ny
                                            isOff = true
                                        end

                                        if isOff then
                                            arrowIdx = arrowIdx + 1

                                             
                                            if not drawings._arrowPool[arrowIdx] then
                                                local okF, fillTri = pcall(Drawing.new, "Triangle")
                                                local okO, outTri = pcall(Drawing.new, "Triangle")
                                                drawings._arrowPool[arrowIdx] = {
                                                    fill = (okF and fillTri) or nil,
                                                    outline = (okO and outTri) or nil
                                                }
                                                if drawings._arrowPool[arrowIdx].fill then drawings._arrowPool[arrowIdx].fill.Visible = false end
                                                if drawings._arrowPool[arrowIdx].outline then drawings._arrowPool[arrowIdx].outline.Visible = false end
                                            end

                                            local slot = drawings._arrowPool[arrowIdx]
                                            if slot.fill and slot.outline then
                                                 
                                                local tipX = scx + nx * radius
                                                local tipY = scy + ny * radius
                                                local bx = scx + nx * (radius + arrowH)
                                                local by = scy + ny * (radius + arrowH)
                                                local perpX = -ny
                                                local perpY = nx
                                                local halfW = arrowW * 0.5

                                                local pA = Vector2.new(bx + perpX * halfW, by + perpY * halfW)
                                                local pB = Vector2.new(bx - perpX * halfW, by - perpY * halfW)
                                                local pC = Vector2.new(tipX, tipY)

                                                 
                                                local oHalfW = halfW * oScale
                                                local oH = arrowH * oScale
                                                local oBx = scx + nx * (radius + oH)
                                                local oBy = scy + ny * (radius + oH)
                                                local oTipX = scx + nx * (radius - (oH - arrowH) * 0.25)
                                                local oTipY = scy + ny * (radius - (oH - arrowH) * 0.25)

                                                slot.outline.PointA = Vector2.new(oBx + perpX * oHalfW, oBy + perpY * oHalfW)
                                                slot.outline.PointB = Vector2.new(oBx - perpX * oHalfW, oBy - perpY * oHalfW)
                                                slot.outline.PointC = Vector2.new(oTipX, oTipY)
                                                slot.outline.Color = config.ArrowOutlineColor
                                                slot.outline.Filled = true
                                                slot.outline.Thickness = 1
                                                slot.outline.Visible = true
                                                pcall(function() slot.outline.ZIndex = 1 end)

                                                slot.fill.PointA = pA
                                                slot.fill.PointB = pB
                                                slot.fill.PointC = pC
                                                slot.fill.Color = config.ArrowColor
                                                slot.fill.Filled = true
                                                slot.fill.Thickness = 1
                                                slot.fill.Visible = true
                                                pcall(function() slot.fill.ZIndex = 69 end)
                                            end
                                        end
                                    end
                                end
                            end

                             
                            for i = arrowIdx + 1, #drawings._arrowPool do
                                local slot = drawings._arrowPool[i]
                                if slot then
                                    if slot.fill then slot.fill.Visible = false end
                                    if slot.outline then slot.outline.Visible = false end
                                end
                            end
                        else
                            for _, ap in ipairs(drawings._arrowPool) do
                                if ap.fill then ap.fill.Visible = false end
                                if ap.outline then ap.outline.Visible = false end
                            end
                        end
                    end)

                    if LocalPlayer then
                        Library:_connect(LocalPlayer.CharacterAdded, function()
                            task.defer(scheduleRebuild)
                        end)
                    end

                    task.defer(scheduleRebuild)

                    local Preview = {
                        Config = config,
                        Container = row,
                        ViewportFrame = viewport,
                        Camera = cam,
                        WorldModel = wm
                    }

                    table.insert(Library._3dPreviews, Preview)

                    function Preview:SetAutoRotate(v)
                        state.autoRotate = (v == true)
                    end

                    function Preview:GetAutoRotate()
                        return state.autoRotate
                    end

                    function Preview:SetFeature(name, v)
                        if name == "Bar position" or name == "BarPosition" then
                            if v == "Left" or v == "Right" or v == "Bottom" then
                                config.BarPosition = v
                            end
                            return
                        end
                        if name == "Box style" or name == "BoxStyle" then
                            if v == "Default" or v == "Corners" then
                                config.BoxStyle = v
                            end
                            return
                        end
                        if name == "Arrow color" or name == "ArrowColor" then
                            if typeof(v) == "Color3" then config.ArrowColor = v end
                            return
                        end
                        if name == "Arrow outline" or name == "ArrowOutlineColor" then
                            if typeof(v) == "Color3" then config.ArrowOutlineColor = v end
                            return
                        end
                        if name == "Arrow radius" or name == "ArrowRadius" then
                            local n = tonumber(v)
                            if n then config.ArrowRadius = math.clamp(n, 20, 1000) end
                            return
                        end
                        v = (v == true)
                        if name == "Name esp" or name == "NameESP" or name == "Name" then
                            config.NameESP = v
                        elseif name == "boxes esp" or name == "BoxesESP" or name == "Boxes" then
                            config.BoxesESP = v
                        elseif name == "Health bar" or name == "HealthBar" or name == "Health" then
                            config.HealthBar = v
                        elseif name == "Armor bar" or name == "ArmorBar" or name == "Armor" then
                            config.ArmorBar = v
                        elseif name == "skeleton" or name == "Skeleton" then
                            config.Skeleton = v
                        elseif name == "Arrows" or name == "arrows" then
                            config.Arrows = v
                        end
                    end

                    function Preview:GetFeature(name)
                        if name == "Bar position" or name == "BarPosition" then
                            return config.BarPosition
                        end
                        if name == "Box style" or name == "BoxStyle" then
                            return config.BoxStyle
                        end
                        if name == "Arrow color" or name == "ArrowColor" then
                            return config.ArrowColor
                        end
                        if name == "Arrow outline" or name == "ArrowOutlineColor" then
                            return config.ArrowOutlineColor
                        end
                        if name == "Arrow radius" or name == "ArrowRadius" then
                            return config.ArrowRadius
                        end
                        if name == "Name esp" or name == "NameESP" or name == "Name" then
                            return config.NameESP
                        elseif name == "boxes esp" or name == "BoxesESP" or name == "Boxes" then
                            return config.BoxesESP
                        elseif name == "Health bar" or name == "HealthBar" or name == "Health" then
                            return config.HealthBar
                        elseif name == "Armor bar" or name == "ArmorBar" or name == "Armor" then
                            return config.ArmorBar
                        elseif name == "skeleton" or name == "Skeleton" then
                            return config.Skeleton
                        elseif name == "Arrows" or name == "arrows" then
                            return config.Arrows
                        end
                        return nil
                    end

                    function Preview:BindToggle(toggle, feature)
                        if not (toggle and type(toggle) == "table" and type(toggle.Set) == "function") then return end
                        if not (toggle.OnChanged and type(toggle.OnChanged) == "function") then
                            Library:_silentSet(toggle, self:GetFeature(feature) == true)
                            return
                        end
                        Library:_silentSet(toggle, self:GetFeature(feature) == true)
                        toggle:OnChanged(function(val)
                            self:SetFeature(feature, val)
                        end)
                    end

                    function Preview:SetArmorValue(value, maxValue)
                        armorState.valueSet = true
                        armorState.value = tonumber(value) or 0
                        armorState.maxValue = tonumber(maxValue) or 100
                    end

                    function Preview:SetArmorPath(valuePath, maxValuePath)
                        armorState.valuePath = (type(valuePath) == "string" and valuePath ~= "") and valuePath or nil
                        armorState.maxValuePath = (type(maxValuePath) == "string" and maxValuePath ~= "") and maxValuePath or nil
                    end

                    function Preview:SetArmorCallback(fn)
                        armorState.valueCallback = (type(fn) == "function") and fn or nil
                    end

                    function Preview:SetArmorInstance(valueObject, maxValueObject)
                        if typeof(valueObject) ~= "Instance" then return end
                        armorState.valueCallback = function()
                            local cur = 0
                            pcall(function() cur = tonumber(valueObject.Value) or 0 end)
                            local mx = 100
                            if maxValueObject and typeof(maxValueObject) == "Instance" then
                                pcall(function() mx = tonumber(maxValueObject.Value) or 100 end)
                            else
                                mx = math.max(cur, armorState._instanceMax or cur)
                                armorState._instanceMax = mx
                            end
                            return cur, mx
                        end
                        pcall(function()
                            armorState._instanceMax = tonumber(valueObject.Value) or 100
                        end)
                    end

                    function Preview:Destroy()
                        hideDrawings()
                        safeRemove(drawings.box)
                        safeRemove(drawings.boxOutline)
                        for i = 1, #drawings.corners do safeRemove(drawings.corners[i]) end
                        for i = 1, #drawings.cornerOutlines do safeRemove(drawings.cornerOutlines[i]) end
                        table.clear(drawings.corners)
                        table.clear(drawings.cornerOutlines)
                        safeRemove(drawings.name)
                        safeRemove(drawings.hp)
                        safeRemove(drawings.hpOutline)
                        safeRemove(drawings.armor)
                        safeRemove(drawings.armorOutline)
                        for _, ap in ipairs(drawings._arrowPool) do
                            safeRemove(ap.fill)
                            safeRemove(ap.outline)
                        end
                        table.clear(drawings._arrowPool)
                        for i = 1, #drawings.skeleton do safeRemove(drawings.skeleton[i]) end
                        table.clear(drawings.skeleton)
                        clearModel()
                        if row and row.Parent then pcall(function() row:Destroy() end) end
                    end

                    return Preview
                end
                return Group
            end
            table.insert(Category._pages, Page)
            if not Category._selectedPage then Page:Select() end
            return Page
        end
        Category._btn = btn
        Category._label = lbl
        Category._indicator = catInd
        Category._icon = iconImg
        Category._container = catContainer
        Category._subBar, Category._pageArea = subBar, pageArea
        table.insert(Window._categories, Category)
        if not Window._selectedCategory or (not Category._isGlobalChat and Window._selectedCategory._isGlobalChat and #Window._categories==2) then Category:Select() end
        return Category
    end
    
    local _mobileToggleSync
    if showMobileBtn then
        local accent = Theme.Accent
        local container = Create("Frame", {
            Name = "MobileToggleContainer",
            BackgroundTransparency = 1,
            Position = UDim2.new(1, -80, 0, 120),
            Size = UDim2.new(0, 70, 0, 70),
            ZIndex = 1,
            Parent = RootGui
        })
        pcall(function() Library._mobileToggleContainer = container end)
        pcall(function()
            local mp = Library and Library._mobileTogglePosition
            if mp and type(mp) == "table" then
                container.Position = UDim2.new(mp.X or 0, mp.XOffset or 0, mp.Y or 0, mp.YOffset or 0)
            end
        end)

        local toggleFrame = Create("Frame", {
            Name = "MobileToggle",
            BackgroundColor3 = Theme.Bg,
            BorderSizePixel = 0,
            Position = UDim2.new(0, 10, 0, 10),
            Size = UDim2.new(0, 50, 0, 50),
            ClipsDescendants = false,
            ZIndex = 3,
            Parent = container
        })
		pcall(function() Library._mobileToggleFrame = toggleFrame end)
        pcall(function() toggleFrame:SetAttribute("DendriteNoTranslate", true) end)
        Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = toggleFrame })

        
        local shadow = Create("ImageLabel", {
            Name = "Shadow",
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 10, 0.5, 10),
            Size = UDim2.new(0, 66, 0, 66),
            Image = "rbxassetid://4996891970",
            ImageColor3 = Color3.fromRGB(0, 0, 0),
            ImageTransparency = 1,
            ScaleType = Enum.ScaleType.Slice,
            SliceCenter = Rect.new(20, 20, 280, 280),
            ZIndex = 2,
            Parent = container
        })

        
        local fillGrad = Create("UIGradient", {
            Rotation = 90,
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0.00, Theme.Bg),
                ColorSequenceKeypoint.new(1.00, Theme.Button)
            }),
            Parent = toggleFrame
        })

        
        local stroke = Create("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = accent, Thickness = 1.5, Transparency = 0.5, Parent = toggleFrame })

    
    local status = Create("Frame", { Name = "StatusIndicator", BackgroundColor3 = Color3.fromRGB(255,85,85), BorderSizePixel = 0, Position = UDim2.new(1, -10, 0, 7), Size = UDim2.new(0, 8, 0, 8), ZIndex = 6, Parent = toggleFrame })
        Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = status })
    local statusStroke = Create("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = Theme.Bg, Thickness = 1, Transparency = 0, Parent = status })
    local statusGlow = Create("ImageLabel", { Name = "StatusGlow", Visible = false, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -10, 0, 7), Size = UDim2.new(0, 18, 0, 18), Image = "rbxassetid://4996891970", ImageColor3 = Color3.fromRGB(255,85,85), ImageTransparency = 1, ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(20,20,280,280), ZIndex = 5, Parent = toggleFrame })

        
        local button = Create("TextButton", { Name = "ToggleButton", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), Text = "", AutoButtonColor = false, ZIndex = 7, Parent = toggleFrame })
        pcall(function() button:SetAttribute("DendriteNoTranslate", true) end)

        
        local icon = Create("Frame", { Name = "Icon", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0, 24, 0, 18), ZIndex = 7, Parent = toggleFrame })
        local function makeLine(name)
            local line = Create("Frame", { Name = name, BackgroundColor3 = Theme.Text, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0, 22, 0, 2), Position = UDim2.new(0.5, 0, 0.5, 0), ZIndex = 7, Parent = icon })
            Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = line })
            return line
        end
        local lineTop = makeLine("Top"); lineTop.Position = UDim2.new(0.5, 0, 0.0, 0)
        local lineMid = makeLine("Mid"); lineMid.Position = UDim2.new(0.5, 0, 0.5, 0)
        local lineBot = makeLine("Bot"); lineBot.Position = UDim2.new(0.5, 0, 1.0, 0)

        
        local function makeRipple()
            local r = Create("Frame", { BackgroundColor3 = accent, BackgroundTransparency = 0.3, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0, 0, 0, 0), ZIndex = 6, Parent = toggleFrame })
            Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = r })
            local max = math.max(toggleFrame.AbsoluteSize.X, toggleFrame.AbsoluteSize.Y) * 1.6
            T(r, 0.4, { Size = UDim2.new(0, max, 0, max), BackgroundTransparency = 1 }):Play()
            task.delay(0.42, function() if r and r.Parent then r:Destroy() end end)
        end

        local function setIcon(open)
            if open then
                
                T(lineTop, 0.18, { Rotation = 45, Position = UDim2.new(0.5, 0, 0.5, 0) }):Play()
                T(lineBot, 0.18, { Rotation = -45, Position = UDim2.new(0.5, 0, 0.5, 0) }):Play()
                T(lineMid, 0.12, { BackgroundTransparency = 1 }):Play()
            else
                
                T(lineTop, 0.18, { Rotation = 0, Position = UDim2.new(0.5, 0, 0.0, 0) }):Play()
                T(lineBot, 0.18, { Rotation = 0, Position = UDim2.new(0.5, 0, 1.0, 0) }):Play()
                T(lineMid, 0.12, { BackgroundTransparency = 0 }):Play()
            end
        end

    local open = root and root.Visible or true
    local function applyState(animated)
            local good = Theme.Good or Color3.fromRGB(85, 255, 127)
            local bad = Theme.Bad or Color3.fromRGB(255, 85, 85)
            status.BackgroundColor3 = open and good or bad
            statusGlow.ImageColor3 = open and good or bad
            if animated then
                
                T(toggleFrame, 0.20, { BackgroundColor3 = open and Theme.Panel or Theme.Bg }):Play()
                T(stroke, 0.20, { Transparency = open and 0.25 or 0.5 }):Play()
                
                local seq = open and ColorSequence.new({
                    ColorSequenceKeypoint.new(0.00, Theme.Panel),
                    ColorSequenceKeypoint.new(1.00, Theme.Bg)
                }) or ColorSequence.new({
                    ColorSequenceKeypoint.new(0.00, Theme.Bg),
                    ColorSequenceKeypoint.new(1.00, Theme.Button)
                })
                fillGrad.Color = seq
            else
                toggleFrame.BackgroundColor3 = open and Theme.Panel or Theme.Bg
                stroke.Transparency = open and 0.25 or 0.5
                fillGrad.Color = open and ColorSequence.new({
                    ColorSequenceKeypoint.new(0.00, Theme.Panel),
                    ColorSequenceKeypoint.new(1.00, Theme.Bg)
                }) or ColorSequence.new({
                    ColorSequenceKeypoint.new(0.00, Theme.Bg),
                    ColorSequenceKeypoint.new(1.00, Theme.Button)
                })
            end
            setIcon(open)
        end
        applyState(false)
        
        _mobileToggleSync = function(newVisible)
            open = newVisible
            if root then root.Visible = open end
            applyState(true)
        end

        
        button.MouseEnter:Connect(function()
            if UserInputService.KeyboardEnabled then
                T(toggleFrame, 0.12, { Size = UDim2.new(0, 52, 0, 52), Position = UDim2.new(0, 9, 0, 9) }):Play()
            end
        end)
        button.MouseLeave:Connect(function()
            if UserInputService.KeyboardEnabled and not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
                T(toggleFrame, 0.12, { Size = UDim2.new(0, 50, 0, 50), Position = UDim2.new(0, 10, 0, 10) }):Play()
            end
        end)

        
        local holding, dragging = false, false
        local pressPos, dragOffset, pressTime
        local DRAG_THRESHOLD = 6

        local function getMouseGuiPos(input)
            
            local ok, inset = pcall(function()
                return SRV("GuiService"):GetGuiInset()
            end)
            local pos
            if input and input.UserInputType == Enum.UserInputType.Touch then
                pos = Vector2.new(input.Position.X, input.Position.Y)
            else
                pos = UserInputService:GetMouseLocation()
            end
            if ok and typeof(inset) == "Vector2" then
                pos = Vector2.new(pos.X, pos.Y - inset.Y)
            end
            return pos
        end

        local function beginPress(inp)
            holding = true; dragging = false; pressTime = tick()
            local mouse = getMouseGuiPos(inp)
            pressPos = Vector2.new(mouse.X, mouse.Y)
            local abs = container.AbsolutePosition
            dragOffset = Vector2.new(mouse.X - abs.X, mouse.Y - abs.Y)
            T(toggleFrame, 0.10, { Size = UDim2.new(0, 48, 0, 48), Position = UDim2.new(0, 11, 0, 11) }):Play()
            makeRipple()
        end

        local function endPress()
            local wasTap = holding and (tick() - (pressTime or tick())) < 0.35 and not dragging
            holding = false
            T(toggleFrame, 0.16, { Size = UDim2.new(0, 50, 0, 50), Position = UDim2.new(0, 10, 0, 10) }):Play()
            if wasTap then
                open = not open
                if _mobileToggleSync then _mobileToggleSync(open) else if root then root.Visible = open end end
                applyState(true)
            end
            dragging = false
                pcall(function()
                    if Library and container then
                        Library._mobileTogglePosition = {
                            X = container.Position.X.Scale,
                            XOffset = container.Position.X.Offset,
                            Y = container.Position.Y.Scale,
                            YOffset = container.Position.Y.Offset
                        }
                    end
                end)
                pressPos = nil; dragOffset = nil
        end

        button.MouseButton1Down:Connect(function() beginPress() end)
        button.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.Touch then beginPress(inp) end
        end)
        button.MouseButton1Up:Connect(endPress)
        self:_connect(UserInputService.InputEnded, function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                if holding then endPress() end
            end
        end)

        self:_connect(UserInputService.InputChanged, function(inp)
            if holding and pressPos and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
                local mouse = getMouseGuiPos(inp)
                if not dragging then
                    local dx = mouse.X - pressPos.X
                    local dy = mouse.Y - pressPos.Y
                    if (dx*dx + dy*dy) > (DRAG_THRESHOLD*DRAG_THRESHOLD) then
                        dragging = true
                    end
                end
                if dragging and dragOffset then
                    local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920,1080)
                    local newX = mouse.X - dragOffset.X
                    local newY = mouse.Y - dragOffset.Y
                    newX = math.max(0, math.min(viewport.X - container.AbsoluteSize.X, newX))
                    newY = math.max(0, math.min(viewport.Y - container.AbsoluteSize.Y, newY))
                    container.Position = UDim2.new(0, newX, 0, newY)
                end
            end
        end)
    end
    
    do
        Library._libraryKeybind = Library._libraryKeybind or Enum.KeyCode.RightShift
        Library._rootFrame = root
        Library._mobileToggleSync = _mobileToggleSync
        if Library._libraryKeyConn then pcall(function() Library._libraryKeyConn:Disconnect() end); Library._libraryKeyConn = nil end
        if self._libraryKeyConn then pcall(function() self._libraryKeyConn:Disconnect() end); self._libraryKeyConn = nil end
        local function syncToggle(newVisible)
            if root then root.Visible = newVisible end
            if Library._mobileToggleSync and typeof(Library._mobileToggleSync) == "function" then
                Library._mobileToggleSync(newVisible)
            end
        end
        Library._libraryKeyConn = self:_connect(UserInputService.InputBegan, function(input, gameProcessed)
            if gameProcessed then return end
            if input.UserInputType == Enum.UserInputType.Keyboard then
                local key = Library._libraryKeybind or Enum.KeyCode.RightShift
                if input.KeyCode == key and Library._rootFrame and Library._rootFrame.Parent then
                    local newVisible = not Library._rootFrame.Visible
                    syncToggle(newVisible)
                end
            end
        end)
        self._libraryKeyConn = Library._libraryKeyConn
        Library._syncToggle = syncToggle
    end
    
    Window.AddTab = Window.AddCategory

    function Window:Add3DPreview(PreviewGroup, options)
        options = options or {}
        local label = tostring(options.Label or "3D ESP Preview")
        local integrated = (options.IntegratedESP ~= false)

        local page
        if PreviewGroup and type(PreviewGroup) == "table" and type(PreviewGroup.AddSection) == "function" then
            page = PreviewGroup:AddSection({ Name = label, Columns = 2 })
        elseif PreviewGroup and type(PreviewGroup) == "table" and type(PreviewGroup.AddPage) == "function" then
            page = PreviewGroup
        else
            return nil
        end

        local left = page:AddPage({ Name = "ESP", Side = 1 })
        local right = page:AddPage({ Name = "Preview", Side = 2, AutoRotateToggle = true })
        local preview = right:Add3DPreviewWidget({
            Label = label,
            CharacterName = options.CharacterName,
            CharacterParts = options.CharacterParts
        })
        preview.Page = page
        preview.LeftGroup = left
        preview.RightGroup = right

        if right and right._autoRotateToggle and preview and preview.SetAutoRotate then
            right._autoRotateToggle:Set(false, true)
            right._autoRotateToggle:OnChanged(function(v)
                preview:SetAutoRotate(v)
            end)
        end

        if integrated then
            left:AddToggle({ Name = "Name esp", Default = false, Callback = function(v) preview:SetFeature("Name esp", v) end })
            left:AddToggle({ Name = "boxes esp", Default = false, Callback = function(v) preview:SetFeature("boxes esp", v) end })
            left:AddDropdown({ Name = "Box style", Default = "Default", Options = {"Default", "Corners"}, Callback = function(v) preview:SetFeature("Box style", v) end })
            left:AddToggle({ Name = "Health bar", Default = false, Callback = function(v) preview:SetFeature("Health bar", v) end })
            left:AddToggle({ Name = "Armor bar", Default = false, Callback = function(v) preview:SetFeature("Armor bar", v) end })
            left:AddDropdown({ Name = "Bar position", Default = "Left", Options = {"Left", "Right", "Bottom"}, Callback = function(v) preview:SetFeature("Bar position", v) end })
            left:AddToggle({ Name = "skeleton", Default = false, Callback = function(v) preview:SetFeature("skeleton", v) end })
            left:AddToggle({ Name = "Arrows", Default = false, Callback = function(v) preview:SetFeature("Arrows", v) end })
            left:AddSlider({ Name = "Arrow radius", Min = 20, Max = 500, Default = 150, Step = 1, Callback = function(v) preview:SetFeature("Arrow radius", v) end })
            left:AddColorpicker({ Name = "Arrow color", Amount = 1, Default = Color3.fromRGB(0, 255, 170), Callback = function(c) preview:SetFeature("Arrow color", c) end })
            left:AddColorpicker({ Name = "Arrow outline", Amount = 1, Default = Color3.fromRGB(18, 20, 19), Callback = function(c) preview:SetFeature("Arrow outline", c) end })
        end

        return preview
    end
    
    function Window:Search(term, suppressHighlight)
        term = tostring(term or ""):lower():gsub("%s+", " "):gsub("^%s*(.-)%s$", "%1") 
        if term == "" then return end
        
        local matches = {}
        local exactMatches = {}
        local fuzzyMatches = {}
        
        local lang = Library and Library._translationLang
        local cache = Library and Library._translationCache or {}
        
        for _, entry in ipairs(Library._searchEntries) do
            local candidateTexts = { entry.textLower }
            if lang and lang ~= "" and lang ~= "en" and entry.originalText then
                local k = tostring(entry.originalText) .. "|" .. tostring(lang)
                local tr = cache[k]
                if tr and tr ~= "" then
                    candidateTexts[#candidateTexts + 1] = string.lower(tr)
                end
            end

            local bestScore = 0
            for _, text in ipairs(candidateTexts) do
                local score = 0
                if text == term then
                    score = 1000
                elseif text:find("^" .. term:gsub("[%-%^%$%(%)%%%.%[%]%*%+%?]", "%%%1")) then
                    score = 800 + (100 - #text)
                elseif text:find(term, 1, true) then
                    score = 600 + (100 - #text)
                else
                    local termChars = {}
                    for i = 1, #term do termChars[i] = term:sub(i,i) end
                    local textPos = 1
                    local matchedChars = 0
                    for _, char in ipairs(termChars) do
                        local found = text:find(char, textPos, true)
                        if found then
                            textPos = found + 1
                            matchedChars = matchedChars + 1
                        else
                            break
                        end
                    end
                    if matchedChars == #termChars and #termChars >= 3 then
                        score = 300 + matchedChars * 10
                    end
                end
                if score > bestScore then bestScore = score end
            end

            if bestScore >= 1000 then
                exactMatches[#exactMatches + 1] = {entry = entry, score = bestScore}
            elseif bestScore >= 600 then
                matches[#matches + 1] = {entry = entry, score = bestScore}
            elseif bestScore >= 300 then
                fuzzyMatches[#fuzzyMatches + 1] = {entry = entry, score = bestScore}
            end
        end
        
        
        local allMatches = {}
        for _, match in ipairs(exactMatches) do allMatches[#allMatches + 1] = match end
        for _, match in ipairs(matches) do allMatches[#allMatches + 1] = match end  
        for _, match in ipairs(fuzzyMatches) do allMatches[#allMatches + 1] = match end
        
        table.sort(allMatches, function(a, b) return a.score > b.score end)
        
        local match = allMatches[1] and allMatches[1].entry
        if not match then return nil end
        
        if Window._selectedCategory ~= match.category then match.category:Select() end
        if match.category._selectedPage ~= match.page then match.page:Select() end
        
        task.defer(function()
            if not match.groupFrame or not match.groupFrame.Parent then return end
            local col = match.groupFrame.Parent
            if col and col:IsA("ScrollingFrame") then
                local absPos = match.groupFrame.AbsolutePosition.Y
                local colAbs = col.AbsolutePosition.Y
                local offset = absPos - colAbs - 6
                if offset < 0 then offset = 0 end
                col.CanvasPosition = Vector2.new(0, offset)
            end
            if not suppressHighlight then
                
                local stroke = nil
                for _, child in ipairs(match.groupFrame:GetChildren()) do if child:IsA("UIStroke") then stroke = child break end end
                if stroke then
                    local origColor, origThick = stroke.Color, stroke.Thickness
                    stroke.Color = Theme.Accent
                    T(stroke,0.15,{Thickness = 3}):Play()
                    task.delay(0.45, function()
                        if stroke and stroke.Parent then
                            T(stroke,0.30,{Thickness = origThick, Color = origColor}):Play()
                        end
                    end)
                end
            end
        end)
        return match
    end
    
    
    Window.LibraryName = libraryName
    
    local function cfgWarn() end 
    local function cfgErr() end 

    local CFG_DEBUG = false
    local function cfgPrint(...)
        if CFG_DEBUG then
            print(...)
        end
    end

    local libRef = self
    local function applyConfigValue(targetId, ctrl, value)
        if not (ctrl and ctrl.Set) then return false end
        if ctrl._skipConfig == true or ctrl._isThemeControl == true then return true end
        local ok, err = pcall(function()
            if ctrl._slots and type(value) == "table" and (value.__ctrl == "Colorpicker" or value.colors) then
                ctrl:_RestoreConfig(value, true)
            elseif ctrl.GetMode and not ctrl.GetToggle and ctrl.SetMode then
                local mode, key = ctrl:GetMode(), value
                if type(value) == "table" and value.__ctrl == "Keybind" then mode, key = value.Mode, value.Key end
                if key == false then key = nil end
                ctrl:Set(key, true)
                ctrl._toggleState, ctrl._isActive = false, false
                ctrl:SetMode(mode, true)
            else
                local applied, reason = libRef:_setValue(targetId, value, true)
                if not applied then error(reason or "Setter failed", 0) end
            end
        end)
        if ok then
            libRef:_dispatchConfigCallback(ctrl)
        else
            warn("Dendrite: unable to restore " .. tostring(targetId) .. ": " .. tostring(err))
        end
        return ok
    end

    self._applyConfigValue = applyConfigValue
    
    
    Window.SaveConfig = function(a, b, c)
        local name = (type(a) == "string" and a) or (type(b) == "string" and b) or ""
        local safe = sanitize(name or "")
        local low = safe:lower()
        if safe == "" or low == "__meta" or low == "__index" then return false end
        
        local autoLoad
        if type(a) == "string" and type(b) == "boolean" then autoLoad = b end
        if type(b) == "string" and type(c) == "boolean" then autoLoad = c end
        if autoLoad == nil then
            local ui = Window._lastConfigUI
            if ui and ui.AutoToggle then
                local selected = ui.Dropdown and ui.Dropdown:Get()
                if not selected or selected == "" then selected = ui.NameBox and ui.NameBox:Get() end
                if type(selected) == "string" and sanitize(selected) == safe then
                    if ui.GetAutoLoadChoice then autoLoad = ui.GetAutoLoadChoice(safe)
                    else autoLoad = ui.AutoToggle:Get() == true end
                end
            end
        end
        if autoLoad == nil then autoLoad = Config.GetAutoLoad(safe) == true end
        if autoLoad and not Config.IsPersistent() then
            warn("Dendrite: autoload cannot persist because readfile/writefile are unavailable")
            return false
        end
        local ok = false
        local okCall, res = pcall(function() return Config.Save(safe, nil, autoLoad) end)
        if okCall and res then
            if Config.GetAutoLoad(safe) ~= autoLoad then
                warn("Dendrite: autoload state verification failed for " .. safe)
                return false
            end
            ok = true
            pcall(function() Config.RecordSave(safe) end)
            
            
        else 
            warn("Dendrite: config save failed for " .. safe .. ": " .. tostring(res))
        end
        return ok
    end
    Window.LoadConfig = function(a, b)
        local name = (type(a) == "string" and a) or (type(b) == "string" and b) or ""
        local safe = sanitize(name or "")
        local low = safe:lower()
        if safe == "" or low == "__meta" or low == "__index" then return end
        libRef._configLoadGeneration = (libRef._configLoadGeneration or 0) + 1
        local generation = libRef._configLoadGeneration
        local okLoad, data = pcall(function() return Config.Load(safe) end)
        if not okLoad or type(data) ~= 'table' then
            warn("Dendrite: unable to load config " .. safe .. " from " .. Config.GetFolder())
            return false
        end
        libRef._configLoadRequested = true
        if libRef._configLoadGeneration ~= generation then return end
        libRef._pendingConfig = {}
        local applied = 0
        for id, value in pairs(data) do
            if libRef._configLoadGeneration ~= generation then return end
            if type(id) == "string" and id:sub(1,2) == "__" then
                
            else
                local targetId = id
                local ctrl = Library._controls[targetId]
                if not ctrl and Library.Flags and Library.Flags[targetId] then
                    ctrl = Library.Flags[targetId]
                    
                    targetId = ctrl.id or targetId
                end
                
                if not ctrl then
                    for k, c in pairs(Library._controls) do
                        local suffix = "/" .. tostring(id)
                        if type(k) == 'string' and k:sub(-#suffix) == suffix then
                            ctrl = c
                            targetId = k
                            break
                        end
                    end
                end
                if not ctrl then
                    if type(id) == "string" then
                        libRef._pendingConfig[id] = value
                    end
                else
                    local ok = applyConfigValue(targetId, ctrl, value)
                    if not ok then libRef._pendingConfig[id] = value end
                    if ok then applied = applied + 1 end
                end
            end
        end
        libRef._loadedConfigName = safe
        local configUI = Window._lastConfigUI
        if configUI then
            if configUI.Dropdown then configUI.Dropdown:Set(safe, true) end
            if configUI.NameBox then configUI.NameBox:Set(safe, true) end
            if configUI.AutoToggle then configUI.AutoToggle:Set(Config.GetAutoLoad(safe) == true, true) end
        end
        do
            local lib = type(data) == 'table' and (data.__library or data.__layout) or nil
            if type(lib) == 'table' then
                if Library and Library._applyExtraConfigState then Library:_applyExtraConfigState(lib) end
                local loadedWindowSize, loadedWindowPos = nil, nil
                local loadedKeybindSize, loadedKeybindPos = nil, nil
                local loadedRadarSize, loadedRadarPos = nil, nil
                local loadedWatermark, loadedMobile = nil, nil

                
                if type(lib.layout) == 'table' then
                    for k,v in pairs(lib.layout) do if lib[k] == nil then lib[k] = v end end
                end
                pcall(function()
                    
                    if lib.window and lib.window.size then
                        local s = deserialize(lib.window.size) or lib.window.size
                        if s then
                            loadedWindowSize = s
                            pcall(function()
                                local targetRoot = root or (Library and Library._rootFrame)
                                if targetRoot then targetRoot.Size = s end
                                Library._librarySize = s
                            end)
                        end
                    end
                    if lib.window and lib.window.position then
                        local p = deserialize(lib.window.position) or lib.window.position
                        if p then
                            loadedWindowPos = p
                            pcall(function()
                                local targetRoot = root or (Library and Library._rootFrame)
                                if targetRoot then targetRoot.Position = p end
                                Library._libraryPosition = p
                            end)
                        end
                    end
                    
                    if lib.keybindList then
                        if type(lib.keybindList) == 'table' and lib.keybindList.size then
                            local ks = deserialize(lib.keybindList.size) or lib.keybindList.size
                            if ks then
                                loadedKeybindSize = ks
                                pcall(function() Library._keybindListSize = ks end)
                            end
                        end
                        local posSrc = nil
                        if type(lib.keybindList) == 'table' and lib.keybindList.position then posSrc = lib.keybindList.position else posSrc = lib.keybindList end
                        local kp = deserialize(posSrc) or posSrc
                        if kp then
                            local kpTable = kp
                            if typeof and typeof(kp) == 'UDim2' then
                                kpTable = { X = kp.X.Scale, XOffset = kp.X.Offset, Y = kp.Y.Scale, YOffset = kp.Y.Offset }
                            elseif type(kp) == 'table' and kp.__t == 'ud2' and type(kp.x) == 'table' and type(kp.y) == 'table' then
                                kpTable = { X = tonumber(kp.x[1]) or 0, XOffset = tonumber(kp.x[2]) or 0, Y = tonumber(kp.y[1]) or 0, YOffset = tonumber(kp.y[2]) or 0 }
                            end
                            Library._keybindListPosition = kpTable
                            loadedKeybindPos = kpTable
                        end
                    end

                    if lib.radar then
                        if type(lib.radar) == 'table' and lib.radar.size then
                            local rs = deserialize(lib.radar.size) or lib.radar.size
                            if rs then
                                loadedRadarSize = rs
                                pcall(function() Library._radarSize = rs end)
                            end
                        end
                        local posSrc = nil
                        if type(lib.radar) == 'table' and lib.radar.position then posSrc = lib.radar.position else posSrc = lib.radar end
                        local rp = deserialize(posSrc) or posSrc
                        if rp then
                            local rpTable = rp
                            if typeof and typeof(rp) == 'UDim2' then
                                rpTable = { X = rp.X.Scale, XOffset = rp.X.Offset, Y = rp.Y.Scale, YOffset = rp.Y.Offset }
                            elseif type(rp) == 'table' and rp.__t == 'ud2' and type(rp.x) == 'table' and type(rp.y) == 'table' then
                                rpTable = { X = tonumber(rp.x[1]) or 0, XOffset = tonumber(rp.x[2]) or 0, Y = tonumber(rp.y[1]) or 0, YOffset = tonumber(rp.y[2]) or 0 }
                            end
                            Library._radarPosition = rpTable
                            loadedRadarPos = rpTable
                        end
                    end
                    
                    if lib.watermark then
                        local wp = deserialize(lib.watermark) or lib.watermark
                        if wp then
                            local wpTable = wp
                            if typeof and typeof(wp) == 'UDim2' then
                                wpTable = { X = wp.X.Scale, XOffset = wp.X.Offset, Y = wp.Y.Scale, YOffset = wp.Y.Offset }
                            end
                            pcall(function() Library:SetWatermarkPosition(wpTable) end)
                            loadedWatermark = wpTable
                        end
                    end
                    
                    if lib.mobileToggle then
                        local mp = deserialize(lib.mobileToggle) or lib.mobileToggle
                        if mp then
                            local mpTable = mp
                            if typeof and typeof(mp) == 'UDim2' then
                                mpTable = { X = mp.X.Scale, XOffset = mp.X.Offset, Y = mp.Y.Scale, YOffset = mp.Y.Offset }
                            end
                            Library._mobileTogglePosition = mpTable
                            loadedMobile = mpTable
                        end
                    end
                end)

                
                local function toUD2(v)
                    if not v then return nil end
                    if typeof and typeof(v) == 'UDim2' then return v end
                    if type(v) == 'table' then
                        if v.__t == 'ud2' and type(v.x) == 'table' and type(v.y) == 'table' then
                            return UDim2.new(tonumber(v.x[1]) or 0, tonumber(v.x[2]) or 0, tonumber(v.y[1]) or 0, tonumber(v.y[2]) or 0)
                        end
                        if v.X and v.Y then return UDim2.new(v.X or 0, v.XOffset or 0, v.Y or 0, v.YOffset or 0) end
                    end
                    return nil
                end
                local function reapplyFromCache()
                    pcall(function()
                        local targetRoot = root or (Library and Library._rootFrame)
                        local conv = toUD2(loadedWindowSize)
                        if conv and targetRoot then targetRoot.Size = conv end
                        local convp = toUD2(loadedWindowPos)
                        if convp and targetRoot then targetRoot.Position = convp end
                    end)
                    pcall(function()
                        local ks = loadedKeybindSize
                        local kp = loadedKeybindPos
                        if (ks or kp) and Library and Library._keybindList and Library._keybindList.Parent then
                            local mf = Library._keybindList:FindFirstChild("MainFrame")
                            if mf then
                                local convk = toUD2(ks)
                                if convk then mf.Size = convk end
                                local convkp = toUD2(kp)
                                if convkp then mf.Position = convkp end
                            end
                        end
                    end)
                    pcall(function()
                        local rs = loadedRadarSize
                        local rp = loadedRadarPos
                        if (rs or rp) and Library and Library._radar and Library._radar.Parent then
                            local mf = Library._radar:FindFirstChild("MainFrame")
                            if mf then
                                local convr = toUD2(rs)
                                if convr then mf.Size = convr end
                                local convrp = toUD2(rp)
                                if convrp then mf.Position = convrp end
                            end
                        end
                    end)
                    pcall(function()
                        if loadedMobile then
                            local mp2 = loadedMobile
                            local cont = (Library and Library._mobileToggleContainer) or (RootGui and RootGui:FindFirstChild("MobileToggleContainer"))
                            if cont and mp2 then cont.Position = UDim2.new(mp2.X or 0, mp2.XOffset or 0, mp2.Y or 0, mp2.YOffset or 0) end
                        end
                    end)
                    pcall(function()
                        if loadedWatermark and type(loadedWatermark) == 'table' then
                            pcall(function() Library:SetWatermarkPosition(loadedWatermark) end)
                        end
                    end)
                end
                if loadedWindowSize or loadedWindowPos or loadedKeybindSize or loadedKeybindPos or loadedRadarSize or loadedRadarPos or loadedWatermark or loadedMobile then
                    reapplyFromCache()
                end
            end
        end
        
    
    end
    Window.ListConfigs = function() return Config.List() end
    Window.DeleteConfig = function(a, b)
        local name = (type(a) == "string" and a) or (type(b) == "string" and b) or ""
        local safe = sanitize(name or "")
        local low = safe:lower()
        if safe == "" or low == "__meta" or low == "__index" then return end
        Config.Delete(safe)
        pcall(function() Config.ClearMeta(safe) end)
    end

    local Themes = {}
    local ThemeBase = sanitize(libraryName)
    local THEME_DIR = tostring(opts.ThemeFolder or opts.ConfigFolder or Library.ThemeFolder or Library.ConfigFolder or ThemeBase)
    local gwT = (type(writefile) == "function") and writefile or nil
    local grT = (type(readfile) == "function") and readfile or nil
    local gdT = (type(delfile) == "function") and delfile or nil
    local gifT = (type(isfolder) == "function") and isfolder or nil
    local gmfT = (type(makefolder) == "function") and makefolder or nil
    local glfT = (type(listfiles) == "function") and listfiles or nil
    local THEME_MEM_MODE = nil

    Library._memThemes = Library._memThemes or {}
    local function memThemeKey() return THEME_DIR end
    local function themesFolder()
        return THEME_DIR .. "/Themes"
    end
    local function themeFilePath(name)
        return themesFolder() .. "/" .. sanitize(name) .. ".json"
    end

    local function themePathVariants(path)
        if type(path) ~= "string" then return path, nil end
        if path:find("/", 1, true) then
            return path, (path:gsub("/", "\\"))
        end
        if path:find("\\", 1, true) then
            return path, (path:gsub("\\", "/"))
        end
        return path, nil
    end
    local function themeRead(path)
        if not grT then return nil end
        local p1, p2 = themePathVariants(path)
        local ok, raw = pcall(function() return grT(p1) end)
        if ok and type(raw) == "string" then return raw end
        if p2 then
            local ok2, raw2 = pcall(function() return grT(p2) end)
            if ok2 and type(raw2) == "string" then return raw2 end
        end
        return nil
    end
    local function themeWrite(path, data)
        if not gwT then return false end
        local p1, p2 = themePathVariants(path)
        local ok = pcall(function() gwT(p1, data) end)
        if ok then return true end
        if p2 then
            local ok2 = pcall(function() gwT(p2, data) end)
            if ok2 then return true end
        end
        return false
    end
    local function themeDelete(path)
        if not gdT then return false end
        local p1, p2 = themePathVariants(path)
        local ok = pcall(function() gdT(p1) end)
        if ok then return true end
        if p2 then
            local ok2 = pcall(function() gdT(p2) end)
            if ok2 then return true end
        end
        return false
    end
    local function ensureThemeFolders()
        if not gmfT then return end
        if gifT and not gifT(THEME_DIR) then pcall(function() gmfT(THEME_DIR) end) end
        if gifT and not gifT(themesFolder()) then pcall(function() gmfT(themesFolder()) end) end
        if not gifT then
            pcall(function() gmfT(THEME_DIR) end)
            pcall(function() gmfT(themesFolder()) end)
        end
    end
    function Themes.Ensure()
        if THEME_MEM_MODE == nil then
            THEME_MEM_MODE = not (gwT and grT)
        end
        if not THEME_MEM_MODE then
            ensureThemeFolders()
        else
            local key = memThemeKey()
            Library._memThemes[key] = Library._memThemes[key] or {}
        end
    end
    function Themes.List()
        Themes.Ensure()
        if THEME_MEM_MODE then
            local key = memThemeKey()
            local out = {}
            for n in pairs(Library._memThemes[key] or {}) do table.insert(out, n) end
            table.sort(out)
            return out
        end
        if glfT and gifT and gifT(themesFolder()) then
            local ok, files = pcall(function() return glfT(themesFolder()) end)
            local out = {}
            if ok and type(files) == "table" then
                for _, f in ipairs(files) do
                    local n = f:match("([^/\\]+)$") or f
                    n = n:gsub("%.json$", "")
                    if n ~= "" and not n:match("^__") then
                        local include = true
                        if grT then
                            local raw = themeRead(f)
                            if type(raw) == "string" and #raw > 0 then
                                local okj, dec = pcall(function() return HttpService:JSONDecode(raw) end)
                                if okj and type(dec) == "table" and type(dec.metadata) == "table" and dec.metadata.__deleted == true then
                                    include = false
                                end
                            end
                        end
                        if include then table.insert(out, n) end
                    end
                end
            end
            table.sort(out)
            return out
        end
        return {}
    end
    function Themes.Save(name, payload)
        Themes.Ensure()
        local s = sanitize(name or "")
        if s == "" then return false end
        local t = payload or {}
        local themePayload = {}
        local fontsPayload = {}
        local ser = Library._serialize
        local srcTheme = (type(t.theme) == "table") and t.theme or Theme
        local srcFonts = (type(t.fonts) == "table") and t.fonts or Fonts
        local pickerByKey = nil
        pcall(function()
            pickerByKey = (Window and Window._lastThemeUI and Window._lastThemeUI.ColorpickersByKey) or nil
        end)
        local function packThemeColorpicker(key)
            if not pickerByKey or type(key) ~= "string" then return nil end
            local cp = pickerByKey[key]
            if type(cp) ~= "table" or type(cp._slots) ~= "table" or not cp._slots[1] then return nil end
            local slot = cp._slots[1]
            local okc, serColor = pcall(function()
                return ser((slot and slot.color) or srcTheme[key] or Theme[key] or Theme.Accent)
            end)
            if not okc then
                serColor = ser(Theme[key] or Theme.Accent)
            end
            return {
                __ctrl = "Colorpicker",
                slots = {
                    {
                        color = serColor,
                        rainbow = (slot and slot.rainbow == true) or false,
                        pulse = (slot and slot.pulse == true) or false,
                        hueOffset = tonumber(slot and slot.hueOffset) or 0,
                        pulseHueOffset = tonumber(slot and slot.pulseHueOffset) or 0,
                    }
                }
            }
        end

        for k, v in pairs(srcTheme) do
            if Theme[k] ~= nil then
                local cpPacked = packThemeColorpicker(k)
                if cpPacked then
                    themePayload[k] = cpPacked
                else
                    local ok, out = pcall(function() return ser(v) end)
                    if ok then themePayload[k] = out end
                end
            end
        end
        for k, v in pairs(srcFonts) do
            if Fonts[k] ~= nil then
                local ok, out = pcall(function() return ser(v) end)
                if ok then fontsPayload[k] = out end
            end
        end
        local meta = { name = s, lastModified = os.time() }
        pcall(function() meta.autoLoad = Themes.GetAutoLoad(s) end)
        pcall(function() meta.path = themeFilePath(s) end)
        local bg = {}
        pcall(function()
            bg.enabled = (Library and Library._bgImageEnabled == true) or false
            bg.id = tostring((Library and Library._bgImageId) or "")
        end)
        local visualOptions = {
            roundToggles = (Library and Library.GetRoundToggles and Library:GetRoundToggles()) or false,
            radarMode = (Library and Library.GetRadarMode and Library:GetRadarMode()) or "square"
        }
        local outObj = { theme = themePayload, fonts = fontsPayload, backgroundImage = bg, visualOptions = visualOptions, metadata = meta }

        if THEME_MEM_MODE then
            local key = memThemeKey()
            Library._memThemes[key] = Library._memThemes[key] or {}
            Library._memThemes[key][s] = outObj
            return true
        end

        local okj, json = pcall(function() return HttpService:JSONEncode(outObj) end)
        if not okj or type(json) ~= "string" then return false end
        ensureThemeFolders()
        local path = themeFilePath(s)
        return themeWrite(path, json) == true
    end
    function Themes.Load(name)
        Themes.Ensure()
        local s = sanitize(name or "")
        if s == "" then return nil end
        local dec
        if THEME_MEM_MODE then
            local key = memThemeKey()
            dec = (Library._memThemes[key] and Library._memThemes[key][s])
        else
            if not grT then return nil end
            local raw = themeRead(themeFilePath(s))
            if type(raw) == "string" and #raw > 0 then
                local okj, d = pcall(function() return HttpService:JSONDecode(raw) end)
                if okj and type(d) == "table" then dec = d end
            end
        end
        if type(dec) ~= "table" then return nil end
        local deser = Library._deserialize
        local themeOut = {}
        local themeColorpickers = {}
        local fontsOut = {}
        if type(dec.theme) == "table" then
            for k, v in pairs(dec.theme) do
                if type(v) == "table" and v.__ctrl == "Colorpicker" and type(v.slots) == "table" then
                    local cp = { __ctrl = "Colorpicker", colors = {}, rainbow = {}, pulse = {}, hueOffsets = {}, pulseHueOffsets = {} }
                    for i = 1, #v.slots do
                        local slot = v.slots[i]
                        if type(slot) == "table" then
                            cp.colors[i] = deser(slot.color)
                            cp.rainbow[i] = slot.rainbow == true
                            cp.pulse[i] = slot.pulse == true
                            cp.hueOffsets[i] = tonumber(slot.hueOffset) or 0
                            cp.pulseHueOffsets[i] = tonumber(slot.pulseHueOffset) or 0
                        else
                            cp.colors[i] = deser(slot)
                            cp.rainbow[i] = false
                            cp.pulse[i] = false
                            cp.hueOffsets[i] = 0
                            cp.pulseHueOffsets[i] = 0
                        end
                    end
                    themeColorpickers[k] = cp
                    themeOut[k] = cp.colors[1]
                else
                    themeOut[k] = deser(v)
                end
            end
        end
        if type(dec.fonts) == "table" then
            for k, v in pairs(dec.fonts) do fontsOut[k] = deser(v) end
        end
        if next(themeColorpickers) == nil then themeColorpickers = nil end
        local bg = nil
        if type(dec.backgroundImage) == "table" then
            bg = { enabled = dec.backgroundImage.enabled == true, id = tostring(dec.backgroundImage.id or "") }
        end
        local visualOptions = nil
        if type(dec.visualOptions) == "table" then
            visualOptions = {
                roundToggles = dec.visualOptions.roundToggles == true,
                radarMode = (type(dec.visualOptions.radarMode) == "string" and dec.visualOptions.radarMode:lower() == "round") and "round" or "square"
            }
        end
        return { theme = themeOut, fonts = fontsOut, themeColorpickers = themeColorpickers, backgroundImage = bg, visualOptions = visualOptions, metadata = dec.metadata }
    end
    function Themes.Delete(name)
        Themes.Ensure()
        local s = sanitize(name or "")
        if s == "" then return end
        if THEME_MEM_MODE then
            local key = memThemeKey()
            if Library._memThemes[key] then Library._memThemes[key][s] = nil end
            return
        end
        local path = themeFilePath(s)
        if gdT then
            themeDelete(path)
        elseif gwT then
            local payload = { metadata = { __deleted = true, name = s, lastModified = os.time() }, theme = {}, fonts = {} }
            local okj, json = pcall(function() return HttpService:JSONEncode(payload) end)
            if okj and type(json) == "string" then themeWrite(path, json) end
        end
    end
    function Themes.SetAutoLoad(name, on)
        Themes.Ensure()
        local s = sanitize(name or "")
        if s == "" then return end
        if THEME_MEM_MODE then
            local key = memThemeKey()
            Library._memThemes[key] = Library._memThemes[key] or {}
            local t = Library._memThemes[key][s] or { metadata = {}, theme = {}, fonts = {} }
            t.metadata = t.metadata or {}
            t.metadata.autoLoad = (on == true) or nil
            t.metadata.lastModified = os.time()
            Library._memThemes[key][s] = t
            return
        end
        if not (grT and gwT) then return end
        local path = themeFilePath(s)
        local obj = {}
        local raw = themeRead(path)
        if type(raw) == "string" and #raw > 0 then
            pcall(function() obj = HttpService:JSONDecode(raw) or {} end)
        else
            if on == true then return end
        end
        obj.metadata = obj.metadata or {}
        obj.metadata.autoLoad = (on == true) or nil
        obj.metadata.lastModified = os.time()
        local okj, json = pcall(function() return HttpService:JSONEncode(obj) end)
        if okj and type(json) == "string" then themeWrite(path, json) end
    end
    function Themes.GetAutoLoad(name)
        Themes.Ensure()
        local s = sanitize(name or "")
        if s == "" then return false end
        if THEME_MEM_MODE then
            local key = memThemeKey()
            local t = Library._memThemes[key] and Library._memThemes[key][s]
            return type(t) == "table" and t.metadata and t.metadata.autoLoad == true
        end
        if not grT then return false end
        local raw = themeRead(themeFilePath(s))
        if type(raw) == "string" and #raw > 0 then
            local okj, dec = pcall(function() return HttpService:JSONDecode(raw) end)
            if okj and type(dec) == "table" and type(dec.metadata) == "table" then return dec.metadata.autoLoad == true end
        end
        return false
    end
    function Themes.MostRecentAutoLoad()
        Themes.Ensure()
        local newest, best
        if THEME_MEM_MODE then
            local key = memThemeKey()
            for name, t in pairs(Library._memThemes[key] or {}) do
                if type(t) == "table" and t.metadata and t.metadata.autoLoad then
                    local ts = tonumber(t.metadata.lastModified or 0) or 0
                    if not newest or ts > newest then newest, best = ts, name end
                end
            end
            return best
        end
        local list = Themes.List()
        for _, name in ipairs(list) do
            local raw = themeRead(themeFilePath(name))
            if type(raw) == "string" and #raw > 0 then
                local okj, dec = pcall(function() return HttpService:JSONDecode(raw) end)
                if okj and type(dec) == "table" and dec.metadata and dec.metadata.autoLoad then
                    local ts = tonumber(dec.metadata.lastModified or 0) or 0
                    if not newest or ts > newest then newest, best = ts, name end
                end
            end
        end
        return best
    end

    Window.ListThemes = function() return Themes.List() end
    Window.SaveTheme = function(name)
        local safe = sanitize(name or "")
        if safe == "" then return false end
        return Themes.Save(safe)
    end
    Window.LoadTheme = function(name)
        local safe = sanitize(name or "")
        if safe == "" then return nil end
        local dec = Themes.Load(safe)
        if dec and Library and Library.ApplyTheme then
            pcall(function() Library:ApplyTheme(dec.theme, dec.fonts) end)
            pcall(function()
                local bg = dec.backgroundImage
                if bg and Library.SetBackgroundImage then
                    Library:SetBackgroundImage(bg.enabled == true, tostring(bg.id or ""))
                end
            end)
            pcall(function()
                local vo = dec and dec.visualOptions
                if vo and Library and Library.SetRoundToggles then
                    Library:SetRoundToggles(vo.roundToggles == true, true)
                end
            end)
            pcall(function()
                local vo = dec and dec.visualOptions
                if vo and Library and Library.SetRadarMode then
                    Library:SetRadarMode(vo.radarMode, true)
                end
            end)
            pcall(function()
                local ui = Window and Window._lastThemeUI
                local map = ui and ui.ColorpickersByKey
                local cpState = dec and dec.themeColorpickers
                if type(map) == "table" and type(cpState) == "table" then
                    for key, state in pairs(cpState) do
                        local ctrl = map[key]
                        if type(ctrl) == "table" and ctrl.Set and type(ctrl._slots) == "table" and ctrl._slots[1] then
                            local color = (type(state.colors) == "table" and state.colors[1]) or dec.theme[key]
                            if color then pcall(function() ctrl:Set(color, 1, true) end) end
                            local slot = ctrl._slots[1]
                            if slot then
                                slot.hueOffset = (type(state.hueOffsets) == "table" and tonumber(state.hueOffsets[1])) or slot.hueOffset or 0
                                slot.pulseHueOffset = (type(state.pulseHueOffsets) == "table" and tonumber(state.pulseHueOffsets[1])) or slot.pulseHueOffset or 0
                            end
                            local wantR = type(state.rainbow) == "table" and state.rainbow[1] == true
                            local wantP = type(state.pulse) == "table" and state.pulse[1] == true
                            if wantR then
                                pcall(function() if ctrl.SetPulse then ctrl:SetPulse(false, 1) end end)
                                pcall(function() if ctrl.SetRainbow then ctrl:SetRainbow(true, 1) end end)
                            elseif wantP then
                                pcall(function() if ctrl.SetRainbow then ctrl:SetRainbow(false, 1) end end)
                                pcall(function() if ctrl.SetPulse then ctrl:SetPulse(true, 1) end end)
                            else
                                pcall(function() if ctrl.SetRainbow then ctrl:SetRainbow(false, 1) end end)
                                pcall(function() if ctrl.SetPulse then ctrl:SetPulse(false, 1) end end)
                            end
                            if slot then
                                slot.hueOffset = (type(state.hueOffsets) == "table" and tonumber(state.hueOffsets[1])) or slot.hueOffset or 0
                                slot.pulseHueOffset = (type(state.pulseHueOffsets) == "table" and tonumber(state.pulseHueOffsets[1])) or slot.pulseHueOffset or 0
                            end
                        end
                    end
                end
            end)
            pcall(function()
                local ui = Window and Window._lastThemeUI
                if not ui then return end
                local bg = dec and dec.backgroundImage
                local on = bg and bg.enabled == true or false
                local id = bg and tostring(bg.id or "") or ""
                if ui.ImageBgToggle and ui.ImageBgToggle.Set then ui.ImageBgToggle:Set(on, true) end
                if ui.ImageBgId and ui.ImageBgId.Set then ui.ImageBgId:Set(id, true) end
                if ui.ImageBgId and ui.ImageBgId._row then ui.ImageBgId._row.Visible = on and true or false end
                if ui.RoundToggles and ui.RoundToggles.Set then
                    local roundOn = (Library and Library.GetRoundToggles and Library:GetRoundToggles()) or false
                    ui.RoundToggles:Set(roundOn, true)
                end
                if ui.RadarMode and ui.RadarMode.Set then
                    local radarMode = (Library and Library.GetRadarMode and Library:GetRadarMode()) or "square"
                    ui.RadarMode:Set((radarMode == "round") and "Round" or "Square", true)
                end
            end)
        end
        return dec
    end
    Window.DeleteTheme = function(a, b)
        local name = (type(a) == "string" and a) or (type(b) == "string" and b) or ""
        local safe = sanitize(name or "")
        if safe == "" then return end
		pcall(function() Themes.SetAutoLoad(safe, false) end)
		Themes.Delete(safe)
    end

    Window.AddThemes = function(self, group, opts)
        opts = opts or {}
        if not group or type(group) ~= "table" or not group.AddDropdown then return nil end
        local uiLabel = tostring(opts.Label or "Themes")
        local namePlaceholder = tostring(opts.Placeholder or "MyThemes")

        local function markThemeControl(c)
            if type(c) == "table" then
                c._skipConfig = true
                c._isThemeControl = true
            end
            return c
        end

        local dd = markThemeControl(group:AddDropdown({
            Name = uiLabel,
            Options = Window.ListThemes(),
            Default = nil,
            Multi = false,
            Search = true,
            Placeholder = "Select a theme"
        }))
        local function refreshList()
            local list = Window.ListThemes() or {}
            dd:SetOptions(list)
        end
        local nameBox = markThemeControl(group:AddTextbox({ Name = "Theme Name", Placeholder = namePlaceholder, Default = "" }))

        local autoToggle, roundTogglesToggle, radarModeDropdown
        local createBtn = group:AddButton({ Name = "Create", Compact = true, Callback = function()
            local raw = ""
            pcall(function() raw = (nameBox and nameBox.Get and nameBox:Get()) or "" end)
            if not raw or raw == "" then return end
            local safe = sanitize(raw)
            if safe == "" then return end
			local okCall, saved = pcall(function() return Window.SaveTheme(safe) end)
			if okCall and saved then
                refreshList()
                task.defer(function()
                    pcall(function() dd:Set(safe, true) end)
                    if nameBox and nameBox.Set then nameBox:Set(safe, true) end
                end)
            end
        end })
        local saveBtn = group:AddButton({ Name = "Save", Compact = true, Callback = function()
            local raw
            pcall(function() raw = dd and dd.Get and dd:Get() end)
            if (not raw or raw == "") then pcall(function() raw = nameBox and nameBox.Get and nameBox:Get() end) end
            if not raw or raw == "" then return end
            local safe = sanitize(raw)
            local wasAutoLoad = false
            pcall(function() wasAutoLoad = autoToggle and autoToggle.Get and autoToggle:Get() end)
			local okCall, saved = pcall(function() return Window.SaveTheme(safe) end)
			if okCall and saved then
                refreshList()
                task.defer(function()
                    pcall(function() dd:Set(safe, true) end)
                    if nameBox and nameBox.Set then nameBox:Set(safe, true) end
                    if wasAutoLoad then
                        pcall(function() Themes.SetAutoLoad(safe, true) end)
                        if autoToggle and autoToggle.Set then autoToggle:Set(true, true) end
                    end
                end)
            end
        end })
        local loadBtn = group:AddButton({ Name = "Load", Compact = true, Callback = function()
            local raw
            pcall(function() raw = dd and dd.Get and dd:Get() end)
            if (not raw or raw == "") then pcall(function() raw = nameBox and nameBox.Get and nameBox:Get() end) end
            if not raw or raw == "" then return end
            local safe = sanitize(raw)
            Window.LoadTheme(safe)
            pcall(function() dd:Set(safe, true) end)
            if nameBox and nameBox.Set then nameBox:Set(safe, true) end
        end })
        local deleteBtn = group:AddButton({ Name = "Delete", Compact = true, Callback = function()
            local raw
            pcall(function() raw = dd and dd.Get and dd:Get() end)
            if (not raw or raw == "") then pcall(function() raw = nameBox and nameBox.Get and nameBox:Get() end) end
            if not raw or raw == "" then return end
            local safe = sanitize(raw)
            Window.DeleteTheme(safe)
            refreshList()
            pcall(function() dd:Set(nil, true) end)
            if nameBox and nameBox.Set then nameBox:Set("", true) end
        end })
        local refreshBtn = group:AddButton({ Name = "Refresh List", Compact = true, Callback = function()
            refreshList()
            local raw = dd:Get()
            local safe = raw and sanitize(raw) or nil
            local on = false
            pcall(function() on = Themes.GetAutoLoad(safe) end)
            if autoToggle and autoToggle.Set then autoToggle:Set(on, true) end
        end })

        local resetBtn = group:AddButton({ Name = "Reset to Default", Compact = true, Callback = function()
            pcall(function()
                if Library and Library.SetBackgroundImage then
                    Library._bgImageEnabled = false
                    Library._bgImageId = ""
                    Library:SetBackgroundImage(false, "")
                end
            end)

            pcall(function() if Library and Library.QueueApplyTheme then Library:QueueApplyTheme(DefaultTheme, DefaultFonts) end end)

            task.defer(function()
                pcall(function() if fr and fr.Set then fr:Set(DefaultFonts.Regular and DefaultFonts.Regular.Name or nil, true) end end)
                pcall(function() if fm and fm.Set then fm:Set(DefaultFonts.Medium and DefaultFonts.Medium.Name or nil, true) end end)
                pcall(function() if fb and fb.Set then fb:Set(DefaultFonts.Bold and DefaultFonts.Bold.Name or nil, true) end end)

                pcall(function()
                    for k, cp in pairs(themePickersByKey or {}) do
                        if cp and cp.Set and DefaultTheme[k] ~= nil then
                            cp:Set(DefaultTheme[k], nil, true)
                        end
                    end
                end)

                pcall(function()
                    if imageBgToggle and imageBgToggle.Set then imageBgToggle:Set(false, true) end
                    if imageBgId and imageBgId.Set then imageBgId:Set("", true) end
                    if imageBgId and imageBgId._row then imageBgId._row.Visible = false end
                end)
                pcall(function()
                    if Library and Library.SetRoundToggles then Library:SetRoundToggles(false, true) end
                    if roundTogglesToggle and roundTogglesToggle.Set then roundTogglesToggle:Set(false, true) end
                end)
                pcall(function()
                    if Library and Library.SetRadarMode then Library:SetRadarMode("square", true) end
                    if radarModeDropdown and radarModeDropdown.Set then radarModeDropdown:Set("Square", true) end
                end)
            end)
        end })
        autoToggle = markThemeControl(group:AddToggle({ Name = "Auto Load Theme", Default = false, Callback = function(on)
            local raw = dd:Get()
            local safe = raw and sanitize(raw) or nil
            if not safe or safe == "" then return end
            pcall(function() Themes.SetAutoLoad(safe, on) end)
        end }))
        roundTogglesToggle = markThemeControl(group:AddToggle({ Name = "Round Toggles", Default = (Library and Library.GetRoundToggles and Library:GetRoundToggles()) or false, Callback = function(on)
            pcall(function() if Library and Library.SetRoundToggles then Library:SetRoundToggles(on == true) end end)
        end }))
        markThemeControl(group:AddToggle({Name="Dendra",Default=not Library.MascotSettings or Library.MascotSettings.Enabled~=false,Callback=function(on) Library:SetDendraEnabled(on) end}))
        markThemeControl(group:AddToggle({Name="Snow",Default=not Library.SnowSettings or Library.SnowSettings.Enabled~=false,Callback=function(on) Library:SetSnowEnabled(on) end}))
        radarModeDropdown = markThemeControl(group:AddDropdown({ Name = "Radar Mode", Options = { "Square", "Round" }, Default = ((Library and Library.GetRadarMode and Library:GetRadarMode()) == "round") and "Round" or "Square", Multi = false, Search = false, Placeholder = "Square", NoTranslateValue = true, Callback = function(v)
            local mode = (tostring(v or ""):lower() == "round") and "round" or "square"
            pcall(function() if Library and Library.SetRadarMode then Library:SetRadarMode(mode) end end)
        end }))

        local _ddSet = dd.Set
        function dd:Set(v, silent)
            _ddSet(self, v, silent)
            local raw = self:Get()
            local safe = raw and sanitize(raw) or nil
            local on = false
            pcall(function() on = Themes.GetAutoLoad(safe) end)
            if autoToggle and autoToggle.Set then autoToggle:Set(on, true) end
            if nameBox and nameBox.Set then nameBox:Set(safe or "", true) end
        end

        local fontItems = Enum.Font:GetEnumItems()
        local fontNames = {}
        local fontByName = {}
        for _, f in ipairs(fontItems) do
            local n = f.Name
            fontByName[n] = f
            table.insert(fontNames, n)
        end
        table.sort(fontNames)

        local function setFontKey(fontKey, fontEnum)
            if not Fonts[fontKey] then return end
            local t = {}; t[fontKey] = fontEnum
            pcall(function() Library:QueueApplyTheme(nil, t) end)
        end

        local fr = markThemeControl(group:AddDropdown({ Name = "Font Regular", Options = fontNames, Default = Fonts.Regular and Fonts.Regular.Name or nil, Multi = false, Search = true, Placeholder = Fonts.Regular and Fonts.Regular.Name or "" , NoTranslateValue = true, Callback = function(v)
            local f = fontByName[tostring(v or "")] ; if f then setFontKey("Regular", f) end
        end }))
        local fm = markThemeControl(group:AddDropdown({ Name = "Font Medium", Options = fontNames, Default = Fonts.Medium and Fonts.Medium.Name or nil, Multi = false, Search = true, Placeholder = Fonts.Medium and Fonts.Medium.Name or "" , NoTranslateValue = true, Callback = function(v)
            local f = fontByName[tostring(v or "")] ; if f then setFontKey("Medium", f) end
        end }))
        local fb = markThemeControl(group:AddDropdown({ Name = "Font Bold", Options = fontNames, Default = Fonts.Bold and Fonts.Bold.Name or nil, Multi = false, Search = true, Placeholder = Fonts.Bold and Fonts.Bold.Name or "" , NoTranslateValue = true, Callback = function(v)
            local f = fontByName[tostring(v or "")] ; if f then setFontKey("Bold", f) end
        end }))
        pcall(function() if fr and fr.Set then fr:Set(Fonts.Regular.Name, true) end end)
        pcall(function() if fm and fm.Set then fm:Set(Fonts.Medium.Name, true) end end)
        pcall(function() if fb and fb.Set then fb:Set(Fonts.Bold.Name, true) end end)

        local themeKeys = {}
        do
            local want = {
                Bg = true,
                Panel = true,
                Stroke = true,
                Accent = true,
                Text = true,
                SubText = true,
                Scrollbar = true,
                RadarGrid = true,
                RadarEnemy = true,
                RadarEnemyOutline = true,
                RadarAlly = true,
                RadarLocal = true,
                RadarLocalOutline = true,
            }
            for k, v in pairs(Theme) do
                if want[k] and typeof(v) == "Color3" then
                    table.insert(themeKeys, k)
                end
            end
            table.sort(themeKeys)
        end

        local themeKeyNames = {
            Bg = "Background",
            Panel = "Panel",
            Stroke = "Outline / Stroke",
            Accent = "Accent",
            Accent2 = "Accent 2",
            Text = "Text",
            SubText = "Sub Text",
            Hover = "Hover",
            Button = "Button",
            Good = "Success",
            Warn = "Warning",
            Bad = "Error",
            Scrollbar = "Scrollbar",
            RadarGrid = "Radar Grid",
            RadarEnemy = "Radar Enemy Dot",
            RadarEnemyOutline = "Radar Enemy Outline",
            RadarAlly = "Radar Team Dot",
            RadarLocal = "Radar Local Dot",
            RadarLocalOutline = "Radar Local Outline",
        }
        local function prettyThemeKey(k)
            local n = themeKeyNames[k]
            if n then return n end
            local s = tostring(k or "")
            s = s:gsub("_", " ")
            s = s:gsub("(%l)(%u)", "%1 %2")
            s = s:gsub("%s+", " ")
            s = s:gsub("^%s+", "")
            s = s:gsub("%s+$", "")
            if s == "" then s = tostring(k) end
            return s
        end

        local themePickers = {}
        local themePickersByKey = {}
        for _, k in ipairs(themeKeys) do
            local cp = markThemeControl(group:AddColorpicker({
                Name = prettyThemeKey(k),
                Default = Theme[k],
                Callback = function(c)
                    local t = {}; t[k] = c
                    pcall(function() Library:QueueApplyTheme(t, nil) end)
                end
            }))
            if type(cp) == "table" then
                cp._themeKey = k
            end
            themePickers[#themePickers+1] = cp
            themePickersByKey[k] = cp
        end

        local imageBgToggle
        local imageBgId
        imageBgToggle = markThemeControl(group:AddToggle({ Name = "Image Background", Default = (Library._bgImageEnabled == true), Callback = function(on)
            pcall(function() Library._bgImageEnabled = (on == true) end)
            if imageBgId and imageBgId._row then imageBgId._row.Visible = on and true or false end
            local id = ""
            pcall(function() id = imageBgId and imageBgId.Get and imageBgId:Get() or tostring(Library._bgImageId or "") end)
            pcall(function() if Library and Library.SetBackgroundImage then Library:SetBackgroundImage(on == true, id) end end)
        end }))
        imageBgId = markThemeControl(group:AddTextbox({ Name = "Image ID", Placeholder = "rbxassetid://...", Default = tostring(Library._bgImageId or ""), Callback = function(v)
            local on = false
            pcall(function() on = imageBgToggle and imageBgToggle.Get and imageBgToggle:Get() end)
            if on and tostring(v or "") ~= "" then
                pcall(function() if Library and Library.SetBackgroundImage then Library:SetBackgroundImage(true, v) end end)
            else
                pcall(function() Library._bgImageId = tostring(v or "") end)
            end
        end }))
        if imageBgId and imageBgId._row then
            local on = false
            pcall(function() on = imageBgToggle and imageBgToggle.Get and imageBgToggle:Get() end)
            imageBgId._row.Visible = on and true or false
        end

        local themeUI = { Dropdown = dd, NameBox = nameBox, Create = createBtn, Save = saveBtn, Load = loadBtn, Delete = deleteBtn, Refresh = refreshBtn, AutoToggle = autoToggle, RoundToggles = roundTogglesToggle, RadarMode = radarModeDropdown, FontRegular = fr, FontMedium = fm, FontBold = fb, Colorpickers = themePickers, ColorpickersByKey = themePickersByKey, ImageBgToggle = imageBgToggle, ImageBgId = imageBgId }
        Window._lastThemeUI = themeUI
        return themeUI
    end
    
    Window.AddGlobalChat = function(self, category, options)
        if Window._globalChat and not Window._globalChat._destroyed then return Window._globalChat end
        return Library:_createGlobalChat(Window, category, options)
    end
    Window.AddConfigSystem = function(self, group, opts)
        opts = opts or {}
        if not group or type(group) ~= "table" or not group.AddDropdown then return nil end
        local cfgLabel = tostring(opts.Label or "Configs")
        local namePlaceholder = tostring(opts.Placeholder or "MyConfig Name")
        local autoToggle, nameBox
        local autoLoadChoices = {}
        local unnamedAutoLoadChoice
        local function displayAutoLoadChoice(name)
            if autoLoadChoices[name] ~= nil then return autoLoadChoices[name] end
            return Config.GetAutoLoad(name) == true
        end
        local function saveAutoLoadChoice(name)
            if autoLoadChoices[name] ~= nil then return autoLoadChoices[name] end
            if unnamedAutoLoadChoice ~= nil then return unnamedAutoLoadChoice end
            return autoToggle and autoToggle:Get() == true
        end

        
        local dd = group:AddDropdown({
            Name = cfgLabel,
            SkipConfig = true,
            Options = Window.ListConfigs(),
            Default = nil,
            Multi = false,
            Search = true,
            Placeholder = "Select a config",
            Callback = function(value)
                local name = type(value) == "string" and sanitize(value) or ""
                if autoToggle then autoToggle:Set(displayAutoLoadChoice(name), true) end
                if nameBox then nameBox:Set(name, true) end
            end
        })
        local function refreshList()
            local list = Window.ListConfigs() or {}
            dd:SetOptions(list)
        end

    
    nameBox = group:AddTextbox({ Name = "Config Name", Placeholder = namePlaceholder, Default = "", SkipConfig = true })

        
        local createBtn = group:AddButton({ Name = "Create", Compact = true, SkipConfig = true, Callback = function()
            local raw = ""
            local okg, tmp = pcall(function() return (nameBox and nameBox.Get and nameBox:Get()) or "" end)
            if okg then raw = tmp end
            if type(raw) == "string" then
                local l = raw:lower()
                if l == "__meta" or l == "__index" then return end
            end
            if not raw or raw == "" then return end
            local safe = sanitize(raw)
            local low = safe:lower()
            if safe == "" or low == "__meta" or low == "__index" then return end
            local choice = saveAutoLoadChoice(safe)
            local okSave, res = pcall(function() return Window.SaveConfig(safe, choice) end)
            if okSave and res then
                autoLoadChoices[safe], unnamedAutoLoadChoice = choice, nil
                refreshList()
                task.defer(function()
                    pcall(function() dd:Set(safe, true) end)
                    if nameBox and nameBox.Set then nameBox:Set(safe, true) end
                end)
            end
        end })
        local saveBtn = group:AddButton({ Name = "Save", Compact = true, SkipConfig = true, Callback = function()
            local raw = nil
            pcall(function() raw = dd and dd.Get and dd:Get() end)
            if (not raw or raw == "") then pcall(function() raw = nameBox and nameBox.Get and nameBox:Get() end) end
            if type(raw) == "string" then
                local l = raw:lower()
                if l == "__meta" or l == "__index" then return end
            end
            if not raw or raw == "" then return end
            local safe = sanitize(raw)
            
            local wasAutoLoad = saveAutoLoadChoice(safe)
            local okSave, res = pcall(function() return Window.SaveConfig(safe, wasAutoLoad == true) end)
            if okSave and res then
                autoLoadChoices[safe], unnamedAutoLoadChoice = wasAutoLoad, nil
                refreshList()
                task.defer(function()
                    pcall(function() dd:Set(safe, true) end)
                    if nameBox and nameBox.Set then nameBox:Set(safe, true) end
                    
                    if autoToggle and autoToggle.Set then autoToggle:Set(displayAutoLoadChoice(safe), true) end
                end)
            end
        end })
        local loadBtn = group:AddButton({ Name = "Load", Compact = true, SkipConfig = true, Callback = function()
            local raw = nil
            pcall(function() raw = dd and dd.Get and dd:Get() end)
            if (not raw or raw == "") then pcall(function() raw = nameBox and nameBox.Get and nameBox:Get() end) end
            if type(raw) == "string" then
                local l = raw:lower()
                if l == "__meta" or l == "__index" then return end
            end
            if not raw or raw == "" then return end
            local safe = sanitize(raw)
            Window.LoadConfig(safe)
            pcall(function() dd:Set(safe, true) end)
            if nameBox and nameBox.Set then nameBox:Set(safe, true) end
        end })
        local deleteBtn = group:AddButton({ Name = "Delete", Compact = true, SkipConfig = true, Callback = function()
            local raw = nil
            pcall(function() raw = dd and dd.Get and dd:Get() end)
            if (not raw or raw == "") then pcall(function() raw = nameBox and nameBox.Get and nameBox:Get() end) end
            if type(raw) == "string" then
                local l = raw:lower()
                if l == "__meta" or l == "__index" then return end
            end
            if not raw or raw == "" then return end
            local safe = sanitize(raw)
            Window.DeleteConfig(safe)
            refreshList()
            pcall(function() dd:Set(nil, true) end)
            if nameBox and nameBox.Set then nameBox:Set("", true) end
        end })

        
        local refreshBtn = group:AddButton({ Name = "Refresh List", SkipConfig = true, Callback = function()
            refreshList()
            
            local raw = dd:Get()
            local safe = raw and sanitize(raw) or nil
            local on = false
            pcall(function() on = displayAutoLoadChoice(safe) end)
            if autoToggle and autoToggle.Set then autoToggle:Set(on, true) end
        end, Compact = true })

        local languages = {
            ["English"] = "en", ["Spanish"] = "es", ["French"] = "fr", ["German"] = "de", ["Portuguese"] = "pt", ["Russian"] = "ru", ["Chinese (Simplified)"] = "zh-CN", ["Chinese (Traditional)"] = "zh-TW", ["Japanese"] = "ja", ["Korean"] = "ko", ["Arabic"] = "ar", ["Hindi"] = "hi", ["Bengali"] = "bn", ["Urdu"] = "ur", ["Indonesian"] = "id", ["Malay"] = "ms", ["Turkish"] = "tr", ["Vietnamese"] = "vi", ["Italian"] = "it", ["Dutch"] = "nl", ["Greek"] = "el", ["Hebrew"] = "he", ["Polish"] = "pl", ["Czech"] = "cs", ["Slovak"] = "sk", ["Hungarian"] = "hu", ["Romanian"] = "ro", ["Swedish"] = "sv", ["Danish"] = "da", ["Norwegian"] = "no", ["Finnish"] = "fi", ["Thai"] = "th", ["Filipino"] = "tl", ["Persian"] = "fa", ["Swahili"] = "sw", ["Afrikaans"] = "af", ["Bulgarian"] = "bg", ["Croatian"] = "hr", ["Serbian"] = "sr", ["Lithuanian"] = "lt", ["Latvian"] = "lv", ["Estonian"] = "et", ["Slovenian"] = "sl", ["Ukrainian"] = "uk", ["Catalan"] = "ca", ["Basque"] = "eu", ["Galician"] = "gl", ["Icelandic"] = "is", ["Macedonian"] = "mk", ["Albanian"] = "sq", ["Armenian"] = "hy", ["Azerbaijani"] = "az", ["Belarusian"] = "be", ["Georgian"] = "ka"
        }
        local langNames = {}
        for n,_ in pairs(languages) do table.insert(langNames, n) end
        table.sort(langNames)
        local langDd = group:AddDropdown({ Name = "Library Language", Options = langNames, Default = "English", Multi = false, Search = true, Placeholder = "English", NoTranslateValue = true, Callback = function(v)
            local name = v or "English"
            local code = languages[name] or "en"
            pcall(function() Library:TranslateTo(code) end)
        end })
        pcall(function() langDd:Set("English", true) end)

        autoToggle = group:AddToggle({ Name = "Auto Load Config", Default = false, SkipConfig = true, Callback = function(on)
            local raw = dd:Get()
            if (not raw or raw == "") and nameBox then raw = nameBox:Get() end
            local safe = raw and sanitize(raw) or nil
            if not safe or safe == "" then
                unnamedAutoLoadChoice = on == true
            else
                autoLoadChoices[safe] = on == true
            end
        end })

        
        dd:OnOpen(function()
            
        end)
        
        local _ddSet = dd.Set
        function dd:Set(v, silent)
            _ddSet(self, v, silent)
            local raw = self:Get()
            local safe = raw and sanitize(raw) or nil
            local on = false
            pcall(function() on = displayAutoLoadChoice(safe) end)
            if autoToggle and autoToggle.Set then autoToggle:Set(on, true) end
            if nameBox and nameBox.Set then nameBox:Set(safe or "", true) end
        end

        
        do
            local cur = dd:Get()
            if cur and cur ~= "" then
                local on = false
                pcall(function() on = displayAutoLoadChoice(cur) end)
                autoToggle:Set(on, true)
            end
        end

    
    local configUI = { Dropdown = dd, NameBox = nameBox, Create = createBtn, Save = saveBtn, Load = loadBtn, Delete = deleteBtn, Refresh = refreshBtn, AutoToggle = autoToggle, GetAutoLoadChoice = saveAutoLoadChoice }
    for _, control in pairs(configUI) do
        if type(control) == "table" then control._skipConfig = true end
    end
    Window._lastConfigUI = configUI
    if Library._loadedConfigName then
        dd:Set(Library._loadedConfigName, true)
    end
    return configUI
    end
    function Library:QueueApplyTheme(themePatch, fontsPatch, opts)
        opts = opts or {}
        local delay = opts.Delay
        if delay == nil then delay = 0.06 end
        if opts.Immediate then
            return self:ApplyTheme(themePatch, fontsPatch)
        end

        if type(themePatch) == "table" then
            self._queuedThemePatch = self._queuedThemePatch or {}
            for k, v in pairs(themePatch) do
                self._queuedThemePatch[k] = v
            end
        end
        if type(fontsPatch) == "table" then
            self._queuedFontsPatch = self._queuedFontsPatch or {}
            for k, v in pairs(fontsPatch) do
                self._queuedFontsPatch[k] = v
            end
        end

        if self._applyThemeQueued then
            return
        end
        self._applyThemeQueued = true
        task.delay(delay, function()
            self._applyThemeQueued = false
            local tp = self._queuedThemePatch
            local fp = self._queuedFontsPatch
            self._queuedThemePatch = nil
            self._queuedFontsPatch = nil
            pcall(function()
                self:ApplyTheme(tp, fp)
            end)
        end)
    end
    
    
    local function autoLoadConfig()
        if libRef._configLoadRequested or libRef._unloaded then return end
        libRef._autoLoadAttempted = true
        libRef._autoLoadState = "Discovering"
        local ok, name = pcall(Config.MostRecentAutoLoad)
        if not ok then
            libRef._autoLoadState, libRef._autoLoadError = "Failed", tostring(name)
            warn("Dendrite: autoload discovery failed in " .. Config.GetFolder() .. ": " .. tostring(name))
            return
        end
        if type(name) ~= "string" or name == "" then
            libRef._autoLoadState = "No enabled saved config"
            return
        end
        libRef._autoLoadSelected = name
        local loaded, err = pcall(Window.LoadConfig, name)
        if not loaded or libRef._loadedConfigName ~= name then
            libRef._autoLoadState, libRef._autoLoadError = "Failed", tostring(err)
            warn("Dendrite: autoload failed for " .. name .. ": " .. tostring(err))
        else
            libRef._autoLoadState = "Loaded"
        end
    end
    self._runAutoLoad = autoLoadConfig
    self:_queueAutoLoad()

    task.spawn(function()
        task.wait(0.05)
        local toLoad
        pcall(function() toLoad = Themes.MostRecentAutoLoad() end)
        if toLoad and type(toLoad) == "string" and #toLoad > 0 then
            pcall(function()
                Window.LoadTheme(toLoad)
                Themes.SetAutoLoad(toLoad, true)
                if Window._lastThemeUI and Window._lastThemeUI.AutoToggle then
                    Window._lastThemeUI.AutoToggle:Set(true, true)
                end
            end)
        end
    end)

    
    task.spawn(function()
        task.wait(1) 
        if Library._keybindListVisible then
            Library:_createKeybindList()
        end
    end)
    
    
    function Window:GetConfigStatus()
        local pending = 0
        for _ in pairs(libRef._pendingConfig or {}) do pending = pending + 1 end
        return {Folder = Config.GetFolder(), Persistent = Config.IsPersistent(), SelectedAutoLoad = Config.MostRecentAutoLoad(), Loaded = libRef._loadedConfigName, PendingControls = pending, StartupState = libRef._autoLoadState, StartupError = libRef._autoLoadError}
    end
    function Window:Unload()
        return Library:Unload()
    end

    self._activeWindow = Window
    if self.GlobalChatSettings and self.GlobalChatSettings.AutoTab ~= false then
        local category=Window:AddCategory({Name="Global Chat",Icon="message-square",_GlobalChat=true})
        category._subBar.Visible=false
        category._pageArea.Position=UDim2.fromOffset(5,5)
        category._pageArea.Size=UDim2.new(1,-10,1,-10)
        Window._globalChat=self:_createGlobalChat(Window,category,{Label="Global Chat"})
    end
    self:_createMascot(Window,RootGui,root)
    Window._snowSurfaces={root,header,content}
    Window._snowSidebar=sidebar
    self:_startSnow(Window,root)
    return Window
end
function Library:SetSnowEnabled(enabled)
    self.SnowSettings=self.SnowSettings or {}
    self.SnowSettings.Enabled=enabled==true
    if self._snow then self._snow:SetEnabled(enabled) end
end
function Library:_startSnow(window,root)
    if self._snow then self._snow:Destroy() end
    local settings=self.SnowSettings or {Enabled=true}
    self.SnowSettings=settings
    local entries,count,elapsed,scan={},0,0,1
    local cap=math.clamp(math.floor(tonumber(settings.MaxFlakes) or 96),0,320)
    local state={}
    self._snow=state
    local sidebar=window._snowSidebar
    local sidebarTransparency=sidebar and sidebar.BackgroundTransparency
    local function sidebarSnow(enabled)
        if sidebar and sidebar.Parent then
            local id=tostring(Library._bgImageId or "")
            sidebar.BackgroundTransparency=(enabled or Library._bgImageEnabled and id~="" and id~="0") and 1 or sidebarTransparency
        end
    end
    sidebarSnow(settings.Enabled~=false)
    local function visible(frame)
        local node=frame
        while node do
            if node:IsA("GuiObject") and not node.Visible or node:IsA("ScreenGui") and node.Enabled==false then return false end
            node=node.Parent
        end
        return frame.Parent~=nil and frame.AbsoluteSize.X>0 and frame.AbsoluteSize.Y>0
    end
    local weatherSeed=math.random()*8192
    local function seed(value)
        local n=math.sin((value+weatherSeed)*127.1+311.7)*43758.5453
        return n-math.floor(n)
    end
    local function makeFlake(layer)
    local flake=Create("Frame",{Name="Snowflake",BackgroundTransparency=1,Active=false,Size=UDim2.fromOffset(8,8),ZIndex=0,Visible=false,Parent=layer})
    flake:SetAttribute("DendriteNoThemeMap",true);flake:SetAttribute("DendriteNoBgImage",true)
    for angle=0,120,60 do
        local arm=Create("Frame",{BorderSizePixel=0,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=0.16,AnchorPoint=Vector2.new(0.5,0.5),
            Position=UDim2.new(0.5,0,0.5,0),Size=UDim2.new(1,0,0,1),Rotation=angle,ZIndex=0,Parent=flake})
        arm:SetAttribute("DendriteNoBgImage",true)
    end
        return flake
    end
    local function add(frame,amount,section)
        if not frame or not frame.Parent or entries[frame] then return end
        if frame==self._radarFrame or frame==self._mobileToggleFrame or frame==self._mobileToggleContainer or frame:FindFirstChildOfClass("UIListLayout") or frame:FindFirstChildOfClass("UIGridLayout") then return end
        if not visible(frame) then return end
        if not section and frame.AutomaticSize and frame.AutomaticSize~=Enum.AutomaticSize.None then return end
        local layer=Create("Frame",{Name="DendriteSnow",BackgroundTransparency=1,Active=false,ClipsDescendants=true,Size=UDim2.new(1,0,1,0),ZIndex=0,Visible=settings.Enabled~=false,Parent=frame})
        layer:SetAttribute("DendriteNoThemeMap",true);layer:SetAttribute("DendriteNoBgImage",true)
        if section then layer.AnchorPoint=Vector2.new(1,1);layer.Position=UDim2.new(1,-6,1,-6);layer.Size=UDim2.new(1,-12,1,-12) end
        local flakes={}
        local size=frame.AbsoluteSize
        local wanted=math.min(amount,math.ceil(size.X*size.Y/22200*1.3)+1)
        for _=1,math.min(wanted,cap-count) do
            flakes[#flakes+1]=makeFlake(layer)
        end
        count=count+#flakes;entries[frame]={Layer=layer,Flakes=flakes,Points={},Limit=amount}
    end
    local function refresh()
        sidebarSnow(settings.Enabled~=false)
        for frame,entry in pairs(entries) do
            if not frame.Parent or not visible(frame) then count=count-#entry.Flakes;entry.Layer:Destroy();entries[frame]=nil end
        end
        for index,frame in ipairs(window._snowSurfaces or {}) do add(frame,index==1 and 56 or index==2 and 10 or 34) end
        for _,target in ipairs(window._mascotTargets or {}) do if target.Kind=="chat" then add(target.Frame,24) end end
        local list=self._keybindList
        if list and list.Parent then list.ZIndexBehavior=Enum.ZIndexBehavior.Sibling end
        local keyFrame=list and list.Parent and list:FindFirstChild("MainFrame")
        add(keyFrame,18)
        add(keyFrame and keyFrame:FindFirstChild("TitleBar"),3)
        local scroll=self._keybindScrollFrame
        if scroll and scroll.Parent then
            for _,entry in ipairs(scroll:GetChildren()) do
                if entry:IsA("Frame") then
                    add(entry,3)
                    add(entry:FindFirstChild("KeyContainer"),2)
                end
            end
        end
        add(self._watermarkFrame,5)
        for _,target in ipairs(window._mascotTargets or {}) do if target.Kind=="section" then add(target.Frame,12,true) end end
        for _,items in ipairs({self._activeNotifications or {},self._activeTopNotifications or {}}) do for _,entry in ipairs(items) do add(entry.frame,6) end end
        local total=0
        for frame,entry in pairs(entries) do
            local size=frame.AbsoluteSize
            entry.Desired=math.min(entry.Limit,math.ceil(size.X*size.Y/22200*1.3)+1)
            total=total+entry.Desired
        end
        local remaining=cap
        for _,entry in pairs(entries) do
            entry.Target=math.min(remaining,math.max(1,math.floor(entry.Desired*math.min(1,cap/math.max(1,total)))))
            remaining=remaining-entry.Target
            while #entry.Flakes>entry.Target do table.remove(entry.Flakes):Destroy();count=count-1 end
        end
        for _,entry in pairs(entries) do
            while #entry.Flakes<entry.Target do entry.Flakes[#entry.Flakes+1]=makeFlake(entry.Layer);count=count+1 end
        end

    end
    local connection=SRV("RunService").RenderStepped:Connect(function(dt)
        if settings.Enabled==false then return end
        elapsed=elapsed+dt;scan=scan+dt
        if scan>=1 then scan=0;refresh() end
        for frame,entry in pairs(entries) do
            local show=visible(frame)
            entry.Layer.Visible=show
            if show then
                local origin,size=entry.Layer.AbsolutePosition,entry.Layer.AbsoluteSize
                local candidates=0
                local breeze=math.sin(elapsed*0.17)*18+math.sin(elapsed*0.07+weatherSeed)*10
                for column=math.floor((origin.X-128)/148),math.ceil((origin.X+size.X+128)/148) do
                    local fall=elapsed*(38+seed(column+13)*22)+seed(column+29)*150
                    for row=math.floor((origin.Y-fall-72)/150),math.ceil((origin.Y+size.Y-fall+72)/150) do
                        local variation=seed(column*71+row*23)
                        local y=row*150+fall+(seed(column*97+row*43)-0.5)*88+math.sin(elapsed*0.2+variation*6.28)*6
                        local x=column*148+74+(seed(column*53+row*89)-0.5)*112+breeze+math.sin(elapsed*0.32+variation*6.28)*14
                        if x>=origin.X-10 and x<=origin.X+size.X and y>=origin.Y-10 and y<=origin.Y+size.Y then
                            candidates=candidates+1
                            local point=entry.Points[candidates] or {}
                            point.X=x-origin.X;point.Y=y-origin.Y;point.Variation=variation
                            entry.Points[candidates]=point
                        end
                    end
                end
                local used=math.min(candidates,#entry.Flakes)
                for index=1,used do
                    local point=entry.Points[math.floor((index-0.5)*candidates/used)+1]
                    local flake=entry.Flakes[index]
                    local diameter=6+math.floor(point.Variation*2)
                    flake.Visible=true;flake.Size=UDim2.fromOffset(diameter,diameter)
                    flake.Rotation=point.Variation*60+math.sin(elapsed*0.25+point.Variation)*8
                    flake.Position=UDim2.fromOffset(point.X,point.Y)
                end
                for index=used+1,#entry.Flakes do entry.Flakes[index].Visible=false end
            end
        end
    end)
    local destroyed
    function state:SetEnabled(enabled)
        settings.Enabled=enabled==true
        sidebarSnow(settings.Enabled)
        for frame,entry in pairs(entries) do entry.Layer.Visible=settings.Enabled and visible(frame) end
    end
    function state:Destroy()
        if self.Destroyed then return end
        self.Destroyed=true;connection:Disconnect();if destroyed then destroyed:Disconnect() end
        sidebarSnow(false)
        for _,entry in pairs(entries) do entry.Layer:Destroy() end
        entries={};if Library._snow==self then Library._snow=nil end
    end
    destroyed=root.Destroying:Connect(function() state:Destroy() end)
    refresh()
end
function Library:SetDendraEnabled(enabled)
    self.MascotSettings=self.MascotSettings or {}
    self.MascotSettings.Enabled=enabled==true
    local mascot=self._activeWindow and self._activeWindow._mascot
    if mascot then mascot:SetEnabled(enabled) end
end
function Library:_mascotSeat(target,point,width)
    local frame=target and target.Frame
    if not frame or not frame.Parent then return end
    local p,size=frame.AbsolutePosition,frame.AbsoluteSize
    local left,right,y=p.X,p.X+size.X,p.Y
    local node=frame
    while node do
        if node:IsA("GuiObject") then
            if not node.Visible then return end
            if node~=frame and node.ClipsDescendants then
                local a,b=node.AbsolutePosition,node.AbsoluteSize
                if y<a.Y or y>a.Y+b.Y then return end
                left=math.max(left,a.X);right=math.min(right,a.X+b.X)
            end
        elseif node:IsA("ScreenGui") and node.Enabled==false then return end
        node=node.Parent
    end
    if right-left<width then return end
    local x=point.X
    return Vector2.new(math.clamp(x,left+width/2,right-width/2),y)
end
function Library:_createMascot(window,gui,root)
    local RunService=SRV("RunService")
    local settings=self.MascotSettings or {}
    self.MascotSettings=settings
    local size=settings.Size or Vector2.new(64,96)
    local image=Create("ImageLabel",{Name="DendriteMascot",Active=false,Image=settings.Image or "rbxassetid://138945895877127",BackgroundTransparency=1,
        Size=UDim2.fromOffset(size.X,size.Y),AnchorPoint=Vector2.new(0.5,math.clamp(tonumber(settings.Seat) or 0.62,0.1,0.95)),ScaleType=Enum.ScaleType.Fit,ZIndex=20000,Visible=false,Parent=gui})
    image:SetAttribute("DendriteNoThemeMap",true)
    local connections,drag,current,ratio,seat={},nil,window._mascotDefault or window._mascotTargets[1],0.5,nil
    local external={{Kind="keybinds"},{Kind="radar"}}
    for _,target in ipairs(external) do window._mascotTargets[#window._mascotTargets+1]=target end
    local function refreshExternal()
        local list=self._keybindList
        external[1].Frame=list and list.Parent and list:FindFirstChild("MainFrame") or nil
        external[2].Frame=self._radarFrame
    end
    local state={Image=image}
    window._mascot=state
    local function connect(signal,fn) connections[#connections+1]=signal:Connect(fn) end
    local function place(position)
        seat=position
        local origin=gui.AbsolutePosition or Vector2.new(0,0)
        image.Position=UDim2.fromOffset(position.X-origin.X,position.Y-origin.Y)
    end
    local function attach(target,position)
        if current~=target then
            if current and current.OnDock then current.OnDock(false) end
            current=target
        end
        if current then
            local frame=current.Frame
            ratio=math.clamp((position.X-frame.AbsolutePosition.X)/math.max(1,frame.AbsoluteSize.X),0,1)
            if current.OnDock then current.OnDock(true) end
        end
        place(position)
    end
    local function nearest(point)
        refreshExternal()
        local best,position,score
        for _,target in ipairs(window._mascotTargets) do
            local candidate=self:_mascotSeat(target,point,size.X)
            if candidate then
                local distance=(candidate.X-point.X)^2+(candidate.Y-point.Y)^2
                if not score or distance<score then best,position,score=target,candidate,distance end
            end
        end
        return best,position
    end
    local function beginDrag(input)
        if not image.Visible or not seat or settings.Enabled==false then return end
        if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
        local point=input.Position
        local left,top=seat.X-size.X/2,seat.Y-size.Y*image.AnchorPoint.Y
        if point.X<left or point.X>left+size.X or point.Y<top or point.Y>top+size.Y then return end
        local ok,objects=pcall(function() return gui.Parent:GetGuiObjectsAtPosition(point.X,point.Y) end)
        if ok then
            for _,object in ipairs(objects) do
                if object:IsA("GuiButton") or object:IsA("TextBox") then return end
            end
        end
        drag={Input=input,Offset=Vector2.new(seat.X-point.X,seat.Y-point.Y)}
    end
    connect(UserInputService.InputBegan,beginDrag)
    connect(UserInputService.InputChanged,function(input)
        if not drag or settings.Enabled==false then return end
        if input==drag.Input or drag.Input.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement then
            local point=Vector2.new(input.Position.X+drag.Offset.X,input.Position.Y+drag.Offset.Y)
            place(point)
        end
    end)
    connect(UserInputService.InputEnded,function(input)
        if drag and (input==drag.Input or input.UserInputType==Enum.UserInputType.MouseButton1 and drag.Input.UserInputType==Enum.UserInputType.MouseButton1) then
            drag=nil
            local target,position=nearest(seat)
            if target then attach(target,position) end
        end
    end)
    function state:GetSeat()
        return current and {Kind=current.Kind,Key=current.Key,Ratio=ratio} or nil
    end
    function state:ResetSeat()
        if current and current.OnDock then current.OnDock(false) end
        current=window._mascotDefault or window._mascotTargets[1];drag=nil;self._pendingSeat=nil
        local frame=current and current.Frame
        ratio=current and current.Kind=="composer" and frame and math.clamp((frame.AbsoluteSize.X-44-size.X/2)/math.max(1,frame.AbsoluteSize.X),0,1) or 0.5
        local position=frame and Library:_mascotSeat(current,Vector2.new(frame.AbsolutePosition.X+frame.AbsoluteSize.X*ratio,frame.AbsolutePosition.Y),size.X)
        image.Visible=position~=nil and settings.Enabled~=false
        if position then attach(current,position) end
    end
    function state:RestoreSeat(value)
        if self.Destroyed or type(value)~="table" or type(value.Kind)~="string" then return false end
        local fraction=tonumber(value.Ratio);if not fraction or fraction~=fraction or fraction==math.huge or fraction==-math.huge then return false end
        if value.Key~=nil and (type(value.Key)~="string" or #value.Key>512) then return false end
        refreshExternal()
        local target
        for _,item in ipairs(window._mascotTargets) do if item.Kind==value.Kind and (value.Key==nil or item.Key==value.Key) then target=item;break end end
        if not target or not target.Frame or not target.Frame.Parent then
            if not self._pendingSeat then self._pendingSince=os.clock() end
            self._pendingSeat=value;self._retrySeatAt=os.clock()+0.25;return false
        end
        self._pendingSeat=nil;drag=nil
        if current~=target and current and current.OnDock then current.OnDock(false) end
        current=target;ratio=math.clamp(fraction,0,1)
        local frame=target.Frame;local position=Library:_mascotSeat(target,Vector2.new(frame.AbsolutePosition.X+frame.AbsoluteSize.X*ratio,frame.AbsolutePosition.Y),size.X)
        image.Visible=position~=nil and settings.Enabled~=false
        if position then attach(target,position) end
        return true
    end
    connect(RunService.Heartbeat,function()
        if not image.Parent or not root.Parent then return end
        refreshExternal()
        if state._pendingSeat and os.clock()>=(state._retrySeatAt or 0) then
            if os.clock()-(state._pendingSince or 0)>5 then state:ResetSeat() else state:RestoreSeat(state._pendingSeat) end
        end
        if current and current.Kind=="keybinds" then
            local frame=current.Frame
            local available=frame and Library:_mascotSeat(current,Vector2.new(frame.AbsolutePosition.X+frame.AbsoluteSize.X*ratio,frame.AbsolutePosition.Y),size.X)
            if not available then state:ResetSeat() end
        end
        if settings.Enabled==false then image.Visible=false;drag=nil;return end
        if drag then image.Visible=true;return end
        local frame=current and current.Frame
        local position=frame and self:_mascotSeat(current,Vector2.new(frame.AbsolutePosition.X+frame.AbsoluteSize.X*ratio,frame.AbsolutePosition.Y),size.X)
        image.Visible=position~=nil
        if position then
            if not seat or seat.X~=position.X or seat.Y~=position.Y then attach(current,position) else place(position) end
            if current.OnDock then current.OnDock(true) end
        end
    end)
    function state:SetEnabled(enabled)
        settings.Enabled=enabled==true
        if not settings.Enabled then
            drag=nil;image.Visible=false
            if current and current.OnDock then current.OnDock(false) end
        end
    end
    function state:Destroy()
        if self.Destroyed then return end
        self.Destroyed=true
        drag=nil
        for _,connection in ipairs(connections) do connection:Disconnect() end
        if current and current.OnDock then current.OnDock(false) end
        image:Destroy();window._mascot=nil
    end
    connect(root.Destroying,function() state:Destroy() end)
    if current then
        local frame=current.Frame
        local x=current.Kind=="composer" and frame.AbsolutePosition.X+frame.AbsoluteSize.X-44-size.X/2 or frame.AbsolutePosition.X+frame.AbsoluteSize.X/2
        local position=self:_mascotSeat(current,Vector2.new(x,frame.AbsolutePosition.Y),size.X)
        if position and settings.Enabled~=false then attach(current,position);image.Visible=true end
    end
    if self._mascotSeatConfig then state:RestoreSeat(self._mascotSeatConfig) end
end
function Library:MakeWindow(o) return self:CreateLibrary(o) end
function Library:NewWindow(o) return self:CreateLibrary(o) end
function Library:SetTheme(t) for k, v in pairs(t or {}) do if Theme[k] ~= nil then Theme[k] = v end end end
function Library:SetFonts(f) for k, v in pairs(f or {}) do if Fonts[k] ~= nil then Fonts[k] = v end end end
function Library:_cloneTable(src)
    local out = {}
    for k, v in pairs(src or {}) do out[k] = v end
    return out
end
function Library:_isRadarOnlyThemePatch(themePatch, fontsPatch)
    if type(fontsPatch) == "table" and next(fontsPatch) ~= nil then
        return false
    end
    if type(themePatch) ~= "table" or next(themePatch) == nil then
        return false
    end
    local radarKeys = self._radarThemeKeys or {}
    for k, _ in pairs(themePatch) do
        if Theme[k] == nil or not radarKeys[k] then
            return false
        end
    end
    return true
end
function Library:_applyRadarThemeFast(themePatch)
    if type(themePatch) ~= "table" then
        return
    end
    local changed = false
    for k, v in pairs(themePatch) do
        if Theme[k] ~= nil and Theme[k] ~= v then
            Theme[k] = v
            changed = true
        end
    end
    self._appliedTheme = self._appliedTheme or self:_cloneTable(Theme)
    for k, v in pairs(themePatch) do
        if self._appliedTheme[k] ~= nil then
            self._appliedTheme[k] = v
        end
    end
    if changed then
        pcall(function()
            if self._updateRadarDisplay then
                self:_updateRadarDisplay()
            end
        end)
    end
end
function Library:ApplyTheme(themePatch, fontsPatch)
    if self:_isRadarOnlyThemePatch(themePatch, fontsPatch) then
        self:_applyRadarThemeFast(themePatch)
        return
    end
    self._appliedTheme = self._appliedTheme or self:_cloneTable(Theme)
    self._appliedFonts = self._appliedFonts or self:_cloneTable(Fonts)
    local oldTheme = self._appliedTheme
    local oldFonts = self._appliedFonts
    local nextTheme = self:_cloneTable(Theme)
    local nextFonts = self:_cloneTable(Fonts)
    for k, v in pairs(themePatch or {}) do if nextTheme[k] ~= nil then nextTheme[k] = v end end
    for k, v in pairs(fontsPatch or {}) do if nextFonts[k] ~= nil then nextFonts[k] = v end end
    local function colorKey(c)
        if typeof(c) ~= "Color3" then return nil end
        local r = math.clamp(math.floor(c.R * 255 + 0.5), 0, 255)
        local g = math.clamp(math.floor(c.G * 255 + 0.5), 0, 255)
        local b = math.clamp(math.floor(c.B * 255 + 0.5), 0, 255)
        return tostring(r) .. "," .. tostring(g) .. "," .. tostring(b)
    end
    local function fontKey(f)
        if typeof(f) ~= "EnumItem" then return nil end
        return f.Name
    end

    local colorMap = {}
    for k, ov in pairs(oldTheme) do
        local nv = nextTheme[k]
        local okO = colorKey(ov)
        if okO and typeof(nv) == "Color3" then
            colorMap[okO] = nv
        end
    end
    local fontMap = {}
    for k, ov in pairs(oldFonts) do
        local nv = nextFonts[k]
        local okF = fontKey(ov)
        if okF and typeof(nv) == "EnumItem" then
            fontMap[okF] = nv
        end
    end
    self:SetTheme(nextTheme)
    self:SetFonts(nextFonts)
    self._appliedTheme = self:_cloneTable(Theme)
    self._appliedFonts = self:_cloneTable(Fonts)

    local function remapColor(inst, prop)
        local ok, cur = pcall(function() return inst[prop] end)
        if not ok then return end
        local ck = colorKey(cur)
        if not ck then return end
        local rep = colorMap[ck]
        if rep ~= nil then pcall(function() inst[prop] = rep end) end
    end
    local function remapFont(inst, prop)
        if inst and inst.GetAttribute and inst.SetAttribute then
            local role = inst:GetAttribute("DendriteFontRole")
            if role == nil then
                local okCur, cur = pcall(function() return inst[prop] end)
                if okCur then
                    if cur == oldFonts.Bold then
                        role = "Bold"
                    elseif cur == oldFonts.Medium then
                        role = "Medium"
                    elseif cur == oldFonts.Regular then
                        role = "Regular"
                    end
                    if role ~= nil then pcall(function() inst:SetAttribute("DendriteFontRole", role) end) end
                end
            end

            if role ~= nil and nextFonts and nextFonts[role] ~= nil then
                pcall(function() inst[prop] = nextFonts[role] end)
                return
            end
        end

        local ok, cur = pcall(function() return inst[prop] end)
        if not ok then return end
        local fk = fontKey(cur)
        if not fk then return end
        local rep = fontMap[fk]
        if rep ~= nil then pcall(function() inst[prop] = rep end) end
    end
    local function remapGradient(inst)
        local ok, cur = pcall(function() return inst.Color end)
        if not ok or typeof(cur) ~= "ColorSequence" then return end
        local keypoints = cur.Keypoints
        if type(keypoints) ~= "table" then return end
        local changed = false
        local out = {}
        for i = 1, #keypoints do
            local kp = keypoints[i]
            local c = kp.Value
            local ck = colorKey(c)
            local nc = (ck and colorMap[ck]) or nil
            if nc and typeof(nc) == "Color3" and nc ~= c then
                changed = true
                out[i] = ColorSequenceKeypoint.new(kp.Time, nc)
            else
                out[i] = ColorSequenceKeypoint.new(kp.Time, c)
            end
        end
        if changed then
            pcall(function() inst.Color = ColorSequence.new(out) end)
        end
    end

    local roots = {}
    if self._rootGui then table.insert(roots, self._rootGui) end
    if self._watermark then table.insert(roots, self._watermark) end
    if self._keybindList then table.insert(roots, self._keybindList) end
    local an = self._activeNotifications or Library._activeNotifications
    if type(an) == "table" then
        for _, entry in ipairs(an) do
            if entry and entry.gui then table.insert(roots, entry.gui) end
        end
    end
    local atn = self._activeTopNotifications or Library._activeTopNotifications
    if type(atn) == "table" then
        for _, entry in ipairs(atn) do
            if entry and entry.gui then table.insert(roots, entry.gui) end
        end
    end
    if self._activeModalNotification and typeof(self._activeModalNotification) == "Instance" then
        table.insert(roots, self._activeModalNotification)
    end

    local skipCache = {}
    local function hasNoThemeMap(inst)
        local cached = skipCache[inst]
        if cached ~= nil then return cached end
        local cur = inst
        local i = 0
        while cur and i < 32 do
            if cur.GetAttribute and cur:GetAttribute("DendriteNoThemeMap") == true then
                skipCache[inst] = true
                return true
            end
            cur = cur.Parent
            i = i + 1
        end
        skipCache[inst] = false
        return false
    end

    local uniqueRoots, rootSeen = {}, {}
    for _, rg in ipairs(roots) do
        if rg and typeof(rg) == "Instance" and not rootSeen[rg] then
            rootSeen[rg] = true
            table.insert(uniqueRoots, rg)
        end
    end

    for _, rootGui in ipairs(uniqueRoots) do
        if rootGui and typeof(rootGui) == "Instance" then
            for _, inst in ipairs(rootGui:GetDescendants()) do
                if not hasNoThemeMap(inst) then
                    if inst:IsA("GuiObject") then
                        remapColor(inst, "BackgroundColor3")
                        remapColor(inst, "BorderColor3")
                    end
                    if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
                        remapColor(inst, "TextColor3")
                        remapColor(inst, "TextStrokeColor3")
                        if inst:IsA("TextBox") then
                            remapColor(inst, "PlaceholderColor3")
                        end
                        remapFont(inst, "Font")
                    end
                    if inst:IsA("ImageLabel") or inst:IsA("ImageButton") then
                        remapColor(inst, "ImageColor3")
                    end
                    if inst:IsA("UIStroke") then
                        remapColor(inst, "Color")
                    end
                    if inst:IsA("ScrollingFrame") then
                        remapColor(inst, "ScrollBarImageColor3")
                    end
                    if inst:IsA("UIGradient") then
                        remapGradient(inst)
                    end
                end
            end
        end
    end

    if self._activeWindow and self._activeWindow._activeUsersFooter then self._activeWindow._activeUsersFooter:ApplyTheme() end
    for _, chat in ipairs(self._globalChats or {}) do chat:_ApplyTheme() end
	pcall(function() if self._applyBackgroundImage then self:_applyBackgroundImage() end end)

    pcall(function()
        if self._updateWatermarkSize then
            self._updateWatermarkSize()
        end
    end)
end

function Library:SetBackgroundImage(enabled, imageId)
    self._bgImageEnabled = (enabled == true)
    self._bgImageId = tostring(imageId or self._bgImageId or "")
    pcall(function() if self._applyBackgroundImage then self:_applyBackgroundImage() end end)
end

function Library:_applyBackgroundImage()
    local enabled = (self._bgImageEnabled == true)
    local id = tostring(self._bgImageId or "")
    local hasId = (id ~= "" and id ~= "0")
    local want = enabled and hasId
    local panelColors = {}
    pcall(function()
        if Theme and typeof(Theme) == "table" then
            if Theme.Bg then table.insert(panelColors, Theme.Bg) end
            if Theme.Bg2 then table.insert(panelColors, Theme.Bg2) end
            if Theme.Panel then table.insert(panelColors, Theme.Panel) end
        end
    end)
    local function isPanelColor(c)
        for _, v in ipairs(panelColors) do
            if c == v then return true end
        end
        return false
    end
    local function normAsset(s)
        s = tostring(s or "")
        s = s:gsub("^%s+", ""):gsub("%s+$", "")
        if s == "" then return "" end

        local lower = s:lower()
        if lower:find("rbxthumb://", 1, true) then
            return s
        end

        if lower:find("rbxassetid://", 1, true) then
            local n = s:match("rbxassetid://(%d+)")
            if n and n ~= "" then return "rbxassetid://" .. n end
            return s
        end

        local n = s:match("[?&]id=(%d+)") or s:match("id=(%d+)") or s:match("(%d+)")
        if n and n ~= "" then
            return "rbxassetid://" .. n
        end

        return s
    end
    local asset = normAsset(id)
    local targets = {}
    if self._rootFrame and self._rootFrame.Parent then table.insert(targets, self._rootFrame) end
    if self._watermarkFrame and self._watermarkFrame.Parent then table.insert(targets, self._watermarkFrame) end
    if self._keybindList and self._keybindList.Parent then
        local mf = self._keybindList:FindFirstChild("MainFrame")
        if mf then table.insert(targets, mf) end
    end
    if self._mobileToggleFrame and self._mobileToggleFrame.Parent then
        table.insert(targets, self._mobileToggleFrame)
    elseif self._mobileToggleContainer and self._mobileToggleContainer.Parent then
        local mt = self._mobileToggleContainer:FindFirstChild("MobileToggle")
        if mt then table.insert(targets, mt) end
    end

    local function setBgT(obj, v)
        if not obj or not obj.IsA then return end
        if not obj:IsA("GuiObject") then return end
        if obj.Name == "DendriteBackgroundImage" then return end
        if obj:GetAttribute("DendriteNoThemeMap") == true then return end
        if obj:GetAttribute("DendriteNoBgImage") == true then return end
        local okColor, bgColor = pcall(function() return obj.BackgroundColor3 end)
        if not okColor or not isPanelColor(bgColor) and obj:GetAttribute("DendriteImageBackgroundTransparent")~=true then return end
        if obj:GetAttribute("DendriteOrigBgT") == nil then
            pcall(function() obj:SetAttribute("DendriteOrigBgT", obj.BackgroundTransparency) end)
        end
        pcall(function() obj.BackgroundTransparency = v end)
    end
    local function restoreBgT(obj)
        if not obj or not obj.IsA then return end
        if not obj:IsA("GuiObject") then return end
        if obj.Name == "DendriteBackgroundImage" then return end
        if obj:GetAttribute("DendriteNoThemeMap") == true then return end
        if obj:GetAttribute("DendriteNoBgImage") == true then return end
        local orig = obj:GetAttribute("DendriteOrigBgT")
        if orig ~= nil then
            pcall(function() obj.BackgroundTransparency = tonumber(orig) or 0 end)
        end
    end
    local function ensureImage(parent)
        local img = parent:FindFirstChild("DendriteBackgroundImage")
        local created = false
        if not img or not img:IsA("ImageLabel") then
            if img and img.Parent then pcall(function() img:Destroy() end) end
            img = Instance.new("ImageLabel")
            img.Name = "DendriteBackgroundImage"
            img.BackgroundTransparency = 1
            img.BorderSizePixel = 0
            img.Size = UDim2.fromScale(1, 1)
            img.Position = UDim2.fromScale(0, 0)
            img.AnchorPoint = Vector2.new(0, 0)
            img.ScaleType = Enum.ScaleType.Crop
            img.ZIndex = math.max(0, (parent.ZIndex or 1) - 1)
            img.Parent = parent
            created = true
        end

        pcall(function()
            local wantRadius = nil
            for _, ch in ipairs(parent:GetChildren()) do
                if ch and ch:IsA("UICorner") then
                    wantRadius = ch.CornerRadius
                    break
                end
            end
            if wantRadius ~= nil then
                local c = img:FindFirstChild("DendriteBackgroundCorner")
                if not c or not c:IsA("UICorner") then
                    if c and c.Parent then pcall(function() c:Destroy() end) end
                    c = Instance.new("UICorner")
                    c.Name = "DendriteBackgroundCorner"
                    c.Parent = img
                end
                c.CornerRadius = wantRadius
            end
        end)

        img.Image = asset
        if created then
            img.ImageTransparency = 0
        end
        local tAttr = img:GetAttribute("DendriteBgImgT")
        if tAttr ~= nil then
            pcall(function() img.ImageTransparency = math.clamp(tonumber(tAttr) or img.ImageTransparency, 0, 1) end)
        end
        img.Visible = true
        pcall(function() img:SetAttribute("DendriteNoThemeMap", true) end)
        return img
    end

    for _, t in ipairs(targets) do
        if want then
            pcall(function() ensureImage(t) end)
            setBgT(t, 1)
            for _, d in ipairs(t:GetDescendants()) do
                setBgT(d, 1)
            end
        else
            local img = t:FindFirstChild("DendriteBackgroundImage")
            if img and img.Parent then pcall(function() img:Destroy() end) end
            restoreBgT(t)
            for _, d in ipairs(t:GetDescendants()) do
                restoreBgT(d)
            end
        end
    end
end
function Library:GetFlag(name)
    return (self.Flags and self.Flags[name]) or self._controls[name]
end
function Library:SetFlag(name, value, silent)
    local c = (self.Flags and self.Flags[name]) or self._controls[name]
    if c and c.Set then c:Set(value, silent) end
end

function Library:LibraryKeybind(key)
    local resolve
    if typeof(key) == "EnumItem" and key.EnumType == Enum.KeyCode then
        resolve = key
    elseif typeof(key) == "string" then
        resolve = Enum.KeyCode[key] or ParseKeyFromString(key)
    elseif type(key) == "table" and key.Value then
        local v = key.Value
        if typeof(v) == "EnumItem" and v.EnumType == Enum.KeyCode then
            resolve = v
        elseif typeof(v) == "string" then
            resolve = Enum.KeyCode[v] or ParseKeyFromString(v)
        end
    end
    resolve = resolve or Enum.KeyCode.RightShift
    self._libraryKeybind = resolve
    
    if self._libraryKeyConn then
        pcall(function() self._libraryKeyConn:Disconnect() end)
        self._libraryKeyConn = nil
    end
    local function syncToggle(newVisible)
        if self._rootFrame then self._rootFrame.Visible = newVisible end
        if self._mobileToggleSync and typeof(self._mobileToggleSync) == "function" then
            self._mobileToggleSync(newVisible)
        end
    end
    self._libraryKeyConn = self:_connect(UserInputService.InputBegan, function(input, gameProcessed)
        if gameProcessed then return end
        if input.UserInputType == Enum.UserInputType.Keyboard then
            local k = self._libraryKeybind or Enum.KeyCode.RightShift
            if input.KeyCode == k and self._rootFrame and self._rootFrame.Parent then
                local newVisible = not self._rootFrame.Visible
                syncToggle(newVisible)
            end
        end
    end)
    self._syncToggle = syncToggle
end


function Library:GetChatAccessKey()
    local settings = self.GlobalChatSettings or {}
    if type(settings.GetAccessKey) == "function" then return settings.GetAccessKey() end
    if type(settings.AccessKey) == "string" and settings.AccessKey ~= "" then return settings.AccessKey end
    local player = SRV("Players").LocalPlayer
    if not player or type(readfile) ~= "function" then return nil end
    local folder = tostring(settings.CredentialFolder or "DendriteChat")
    local ok, key = pcall(readfile, folder .. "/" .. tostring(player.UserId) .. ".key")
    if ok and type(key) == "string" then return key:match("^%s*(.-)%s*$") end
end

function Library:SetChatAccessKey(key, remember)
    assert(type(key) == "string" and #key == 46 and key:match("^dc_[%w_-]+$"), "Invalid chat credential")
    self.GlobalChatSettings.AccessKey = key
    if remember then
        local player = SRV("Players").LocalPlayer
        assert(player and type(writefile) == "function", "Saving chat access requires a local player and filesystem support")
        local folder = tostring(self.GlobalChatSettings.CredentialFolder or "DendriteChat")
        if type(makefolder) == "function" then pcall(makefolder,folder) end
        writefile(folder .. "/" .. tostring(player.UserId) .. ".key",key)
    end
    return true
end

function Library:CreateChatTransport(options)
    options = options or {}
    local endpoint = tostring(options.Endpoint or ""):gsub("/+$", "")
    local secure = endpoint:match("^https://[%w%.%-]+:?%d*$")
    local localTest = options.AllowLocalhost == true and (endpoint:match("^http://127%.0%.0%.1:?%d*$") or endpoint:match("^http://localhost:?%d*$"))
    assert(secure or localTest, "Global chat requires an HTTPS origin")
    local requester = options.Request or request or http_request or (syn and syn.request) or (http and http.request)
    assert(type(requester) == "function", "Global chat requires executor HTTP request support")
    local adapter = {ManagesStatus=true, LastError=nil, _generation=0}
    local token, expiresAt, authenticating = nil, 0, false
    local lastTypingAt=-math.huge
    local wasTyping=false
    local wasHidden=false
    local publicClientId
    local function clientId()
        if publicClientId then return publicClientId end
        local player=SRV("Players").LocalPlayer
        local folder=tostring((Library.GlobalChatSettings or {}).CredentialFolder or "DendriteChat")
        local path=folder.."/client-"..tostring(player and player.UserId or 0)..".id"
        if type(readfile)=="function" then
            local ok,value=pcall(readfile,path)
            if ok and type(value)=="string" and #value>=32 and #value<=64 and value:match("^[%w_-]+$") then publicClientId=value end
        end
        if not publicClientId then
            publicClientId=HttpService:GenerateGUID(false)
            if type(writefile)=="function" then
                if type(makefolder)=="function" then pcall(makefolder,folder) end
                pcall(writefile,path,publicClientId)
            end
        end
        return publicClientId
    end
    local function now() return DateTime.now().UnixTimestampMillis end
    local function call(path, method, data, authenticated, timeout)
        local sentToken=token
        local headers = {["Content-Type"]="application/json"}
        if authenticated and token then headers.Authorization="Bearer "..token end
        local requestData={Url=endpoint..path,Method=method,Headers=headers,Timeout=timeout or 25}
        if data then requestData.Body=HttpService:JSONEncode(data) end
        local ok,response=pcall(requester,requestData)
        if not ok or type(response)~="table" then return 0,{error="network_unavailable"} end
        if authenticated and sentToken~=token then return 409,{error="stale_session"} end
        local status=tonumber(response.StatusCode or response.Status) or 0
        local decoded,result=pcall(function() return HttpService:JSONDecode(response.Body or response.body or "") end)
        if not decoded or type(result)~="table" then return status,{error="invalid_response"} end
        if status==200 and type(result.settings)=="table" then
            local revision=result.settings.Revision
            if type(revision)=="number" and (not adapter._revision or revision>=adapter._revision) then
                if adapter._revision and revision>adapter._revision then adapter._resetCursor=true end
                adapter._revision=revision
                if type(options.OnSettings)=="function" then pcall(options.OnSettings,result.settings) end
            end
        end
        if status==200 and type(result.timeoutRemaining)=="number" and type(options.OnTimeout)=="function" then pcall(options.OnTimeout,result.timeoutRemaining) end
        local freshBadges=type(result.badgeVersion)~="number" or result.badgeVersion>=(adapter._badgeCursor or -1)
        if status==200 and freshBadges and type(result.badgeVersion)=="number" then adapter._badgeCursor=result.badgeVersion end
        if status==200 and freshBadges and type(result.updates)=="table" and type(options.OnBadgeUpdates)=="function" then pcall(options.OnBadgeUpdates,result.updates) end
        if status==200 and type(result.activeUsers)=="number" and type(options.OnActiveUsers)=="function" then pcall(options.OnActiveUsers,result.activeUsers,true) end
        if status==200 and type(result.announcementVersion)=="number" and result.announcementVersion>=(adapter._announcementCursor or -1) then
            adapter._announcementCursor=result.announcementVersion
            if type(options.OnAnnouncement)=="function" then pcall(options.OnAnnouncement,result.announcement) end
        end
        if status==200 and type(result.pollVersion)=="number" and result.pollVersion>=(adapter._pollCursor or -1) then
            adapter._pollCursor=result.pollVersion
            if type(options.OnPoll)=="function" then pcall(options.OnPoll,result.poll) end
        end
        if status==200 and type(result.badgeEnabled)=="boolean" and type(options.OnBadgeState)=="function" then pcall(options.OnBadgeState,result.badgeEnabled) end
        if status==200 and type(result.admin)=="boolean" and type(options.OnAdmin)=="function" then pcall(options.OnAdmin,result.admin) end
        return status,result
    end
    local function session(generation)
        if token and expiresAt-now()>30000 then return true end
        while authenticating and adapter._generation==generation do task.wait(0.05) end
        if adapter._generation~=generation then return false end
        if token and expiresAt-now()>30000 then return true end
        authenticating=true
        local ok,result=pcall(function()
            local player=SRV("Players").LocalPlayer
            if not player then error("player_unavailable",0) end
            local accessKey=type(options.GetAccessKey)=="function" and options.GetAccessKey() or options.AccessKey
            local status,data
            if type(accessKey)=="string" and accessKey~="" then
                status,data=call('/v1/auth','POST',{accessKey=accessKey},false,10)
            else
                status,data=call('/v1/guest','POST',{userId=player.UserId,clientId=clientId()},false,10)
            end
            if status~=200 then error(data.error or "authentication_failed",0) end
            if not player or type(data.profile)~="table" or data.profile.UserId~=player.UserId then error("credential_account_mismatch",0) end
            if type(data.token)~="string" or not data.token:match("^[%w_-]+$") or #data.token~=43 or type(data.expiresAt)~="number" then error("invalid_session",0) end
            if adapter._generation~=generation then return false end
            token,expiresAt=data.token,data.expiresAt
            adapter._badgeCursor=-1;adapter._announcementCursor=-1;adapter._pollCursor=-1
            adapter.Profile=data.profile
            adapter._freshSession=true
            return true
        end)
        authenticating=false
        if not ok then adapter.LastError=tostring(result); token=nil; expiresAt=0; return false end
        return result==true
    end
    function adapter:Connect(onMessage,onStatus)
        self._generation=self._generation+1
        local generation=self._generation
        local cursor,failures=0,0
        local reported
        local function report(state,details)
            if self._generation~=generation then return end
            if state=="Reconnecting" then self._freshSession=false end
            if reported==state and not details then return end
            reported=state; onStatus(state,self.Profile,details)
        end
        self._report=report
        report("Connecting")
        task.spawn(function()
            local missed=0
            while self._generation==generation do
                task.wait(5)
                if self._generation~=generation then break end
                if type(options.IsVisible)~="function" or options.IsVisible() then
                    local code,data=call('/healthz','GET',nil,false,5)
                    if self._generation~=generation then break end
                    if code~=200 or data.ok~=true then
                        missed=missed+1
                        if missed>=3 then self.LastError="server_unreachable"; report("Reconnecting") end
                    else missed=0
                    end
                end
            end
        end)
        task.spawn(function()
            local version=-1
            while self._generation==generation do
                task.wait(0.15)
                if self._generation~=generation then break end
                if token and (type(options.IsVisible)~="function" or options.IsVisible()) then
                    local code,data=call('/v1/typing?version='..tostring(version)..'&wait=15','GET',nil,true,20)
                    if self._generation~=generation then break end
                    if code==200 and type(data.users)=="table" and type(data.version)=="number" then
                        version=data.version
                        if type(options.OnTyping)=="function" then options.OnTyping(data.users) end
                    else
                        if type(options.OnTyping)=="function" then options.OnTyping({}) end
                        task.wait(2)
                    end
                else version=-1; task.wait(1) end
            end
        end)
        task.spawn(function()
            local initial=true
            while self._generation==generation do
                local visible=type(options.IsVisible)~="function" or options.IsVisible() or type(options.PollWhenHidden)=="function" and options.PollWhenHidden()
                if not visible then initial=true;task.wait(0.5)
                elseif not session(generation) then
                    if self._generation~=generation then break end
                    failures=math.min(failures+1,5)
                    local delay=math.min(30,2^failures)+math.random()
                    report("Reconnecting",{RetryIn=math.ceil(delay),Reason="Server unavailable"})
                    task.wait(delay)
                else
                    if self._generation~=generation then break end
                    if self._freshSession then self._freshSession=false; report("Connected") end
                    local pollToken=token
                    local status,data=call('/v1/messages?after='..string.format('%.0f',cursor)..'&wait='..(initial and '0' or '20')..'&limit='..tostring(math.clamp(math.floor(tonumber(options.InitialHistoryLimit) or 10),1,60))..'&badges='..tostring(self._badgeCursor or -1),'GET',nil,true)
                    if self._generation~=generation then break end
                    if self._resetCursor then
                        cursor=0;initial=true;self._resetCursor=false;task.wait(0.05)
                    elseif status==200 and type(data.messages)=="table" and type(data.cursor)=="number" and data.cursor>=0 then
                        failures=0; self.LastError=nil
                        report("Connected")
                        for _,id in ipairs(type(data.deleted)=="table" and data.deleted or {}) do onMessage({Id=id,Deleted=true}) end
                        for _,message in ipairs(data.messages) do
                            if self._generation~=generation then break end
                            onMessage(message,not initial)
                        end
                        cursor=data.cursor;initial=false
                        task.wait(0.25)
                    else
                        self.LastError=tostring(data.error or "connection_failed")
                        if status==401 and token==pollToken then token=nil; expiresAt=0 end
                        failures=math.min(failures+1,5)
                        local delay=(status==401 or status==409) and 0.5 or math.min(30,2^failures)+math.random()
                        local reason=data.error=="shutdown" and "Server restarting" or status==401 and "Refreshing connection" or "Connection lost"
                        if status~=429 and status~=409 then report("Reconnecting",{RetryIn=math.ceil(delay),Reason=reason}) end
                        task.wait(delay)
                    end
                end
            end
        end)
        if type(options.OnActiveUsers)=="function" then task.spawn(function()
            while self._generation==generation do
                local code=0;local currentToken=token
                if session(generation) and self._generation==generation then currentToken=token;code=call('/v1/stats','GET',nil,true,6) end
                if code~=200 and self._generation==generation then pcall(options.OnActiveUsers,nil,false);if code==401 and token==currentToken then token=nil;expiresAt=0 end end
                task.wait(5)
            end
        end) end
        if type(options.OnAnnouncement)=="function" then task.spawn(function()
            while self._generation==generation do
                if session(generation) and self._generation==generation then
                    local pollToken=token
                    local code=call('/v1/announcements?version='..tostring(self._announcementCursor or -1)..'&wait=20','GET',nil,true,25)
                    if code==401 and token==pollToken then token=nil;expiresAt=0 end
                    task.wait(code==200 and 0.1 or 2)
                else task.wait(2) end
            end
        end) end
        if type(options.OnPoll)=="function" then task.spawn(function()
            while self._generation==generation do
                if session(generation) and self._generation==generation then
                    local pollToken=token
                    local code=call('/v1/polls?version='..tostring(self._pollCursor or -1)..'&wait=20','GET',nil,true,25)
                    if code==401 and token==pollToken then token=nil;expiresAt=0 end
                    task.wait(code==200 and 0.1 or 2)
                else task.wait(2) end
            end
        end) end
        task.spawn(function()
            while self._generation==generation do
                if session(generation) and self._generation==generation then call('/v1/presence','POST',{placeId=game and game.PlaceId and game.PlaceId>0 and game.PlaceId or nil,universeId=game and game.GameId and game.GameId>0 and game.GameId or nil},true,5) end
                task.wait(20)
            end
        end)
        return function()
            if self._generation~=generation then return end
            local previousToken=token
            if self._generation==generation then self._generation=self._generation+1 end
            token=nil; expiresAt=0
            if previousToken then task.spawn(function() pcall(requester,{Url=endpoint..'/v1/session',Method='DELETE',Headers={Authorization='Bearer '..previousToken},Timeout=5}) end) end
            if type(options.OnActiveUsers)=="function" then pcall(options.OnActiveUsers,nil,false) end
            self._report=nil
        end
    end
    function adapter:SetTyping(active,hidden)
        if not token then return end
        if active==wasTyping and (hidden==true)==wasHidden and (not active or os.clock()-lastTypingAt<2) then return end
        wasTyping=active
        wasHidden=hidden==true
        lastTypingAt=os.clock()
        local generation=self._generation
        task.spawn(function()
            if self._generation==generation then call('/v1/typing','POST',{typing=active==true,hidden=hidden==true},true,5) end
        end)
    end
    function adapter:ReactAnnouncement(id,enabled)
        if not session(self._generation) then return false end
        local status=call('/v1/announcements/react','POST',{id=id,enabled=enabled==true},true,10)
        return status==200
    end
    function adapter:VotePoll(id,choice)
        if not session(self._generation) then return false end
        local status=call('/v1/polls/vote','POST',{id=id,choice=choice},true,10)
        return status==200
    end
    function adapter:Admin(action,data)
        if not session(self._generation) then return false,"reconnecting" end
        local status,result=call("/v1/admin/"..action,"POST",data,true,10)
        if status==403 then if type(options.OnAdmin)=="function" then pcall(options.OnAdmin,false) end end
        return status==200 and result or false,result.error
    end
    function adapter:Delete(id)
        local generation=self._generation
        if not session(generation) then return false end
        local status,data=call('/v1/messages/delete','POST',{id=tostring(id)},true,10)
        if status==401 and self._generation==generation then
            token=nil;expiresAt=0
            if session(generation) then status,data=call('/v1/messages/delete','POST',{id=tostring(id)},true,10) end
        end
        return status==200 and data.ok==true,data.error
    end
    function adapter:Send(text,clientId,hidden,replyId)
        local generation=self._generation
        if not session(generation) then
            if self._report then self._report("Reconnecting") end
            return false,self.LastError or "authentication_failed"
        end
        local status,data=call('/v1/messages','POST',{text=text,clientId=clientId,hidden=hidden==true,replyId=replyId,adminBadge=self.AdminBadge~=false,placeId=game and game.PlaceId and game.PlaceId>0 and game.PlaceId or nil,universeId=game and game.GameId and game.GameId>0 and game.GameId or nil},true,12)
        if status~=200 or type(data.message)~="table" then
            if status==401 then token=nil; expiresAt=0 end
            self.LastError=tostring(data.error or "send_failed")
            if (status==0 or status==401 or status>=500) and self._report then self._report("Reconnecting") end
            return false,self.LastError,tonumber(data.retryAfter)
        end
        return data.message
    end
    return adapter
end

function Library:_createAnnouncementOverlay(chat,bind,connect)
    local overlay={_animations={},_destroyed=false}
    local function node(kind,props,parent,role)
        props.Parent=parent
        if kind=="Frame" or kind=="CanvasGroup" or kind=="TextButton" or kind=="TextLabel" or kind=="ImageLabel" or kind=="ScrollingFrame" then props.BorderSizePixel=0 end
        local value=Create(kind,props);if role then bind(value,"BackgroundColor3",role) end;return value
    end
    local function round(value,radius) Create("UICorner",{CornerRadius=UDim.new(0,radius),Parent=value}) end
    local function text(parent,value,size,role)
        local label=node("TextLabel",{BackgroundTransparency=1,Text=value,TextSize=size,RichText=false,TextWrapped=false,ZIndex=3},parent)
        bind(label,"TextColor3",role or "Text");bind(label,"Font","Medium",true);label:SetAttribute("DendriteNoTranslate",true);return label
    end
    local layer=node("Frame",{Name="GlobalAnnouncementOverlay",Visible=false,BackgroundTransparency=1,Size=UDim2.new(1,0,1,0),ZIndex=30000},self._rootGui or chat.Page._frame)
    local card=node("CanvasGroup",{Name="GlobalAnnouncement",GroupTransparency=1,BackgroundTransparency=0,AnchorPoint=Vector2.new(0.5,0),ZIndex=2},layer,"Panel");round(card,14)
    local border=Create("UIStroke",{Thickness=1,Transparency=0.35,Parent=card});bind(border,"Color","Stroke")
    local scale=Create("UIScale",{Scale=1,Parent=card})
    local image=node("ImageLabel",{Name="AnnouncementDendra",BackgroundTransparency=1,Image="rbxassetid://86429033900670",ScaleType=Enum.ScaleType.Fit,AnchorPoint=Vector2.new(0.5,0),Position=UDim2.new(0.5,0,0,12),ZIndex=3},card)
    local caption=text(card,"GLOBAL ANNOUNCEMENT",9,"SubText")
    local scroll=node("ScrollingFrame",{Name="AnnouncementTextViewport",BackgroundTransparency=1,ScrollBarThickness=2,CanvasSize=UDim2.new(0,0,0,0),ScrollingDirection=Enum.ScrollingDirection.Y,ClipsDescendants=true,ZIndex=4},card);bind(scroll,"ScrollBarImageColor3","Accent")
    local message=text(scroll,"",15,"Text");message.Name="AnnouncementText";message.ZIndex=5;bind(message,"Font","Regular",true);message.TextWrapped=true;message.TextYAlignment=Enum.TextYAlignment.Top
    local function reactionColor() return Theme.Button:Lerp(Theme.Text,overlay.Reacted and 0.065 or overlay.Hovered and 0.035 or 0) end
    local reaction=node("TextButton",{Name="AnnouncementReaction",Text="",AutoButtonColor=false,AnchorPoint=Vector2.new(0.5,0),Size=UDim2.fromOffset(64,34),ZIndex=3},card,reactionColor);round(reaction,11)
    local reactionBorder=Create("UIStroke",{Thickness=1,Transparency=0.6,Parent=reaction});bind(reactionBorder,"Color","Stroke")
    local reactionScale=Create("UIScale",{Scale=1,Parent=reaction})
    local emoji=text(reaction,"",21,"Text");emoji.Name="AnnouncementEmoji";emoji.Position=UDim2.fromOffset(10,3);emoji.Size=UDim2.fromOffset(26,28)
    local countPlate=node("Frame",{Name="AnnouncementCountPlate",BackgroundTransparency=1,AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-9,0.5,0),Size=UDim2.fromOffset(24,22),ZIndex=4},reaction)
    local count=text(countPlate,"0",11,"SubText");bind(count,"Font","Bold",true);count.Name="AnnouncementReactionCount";count.ZIndex=5;count.Size=UDim2.new(1,0,1,0)
    bind(count,"TextColor3",function() return overlay.Reacted and Theme.Text or Theme.SubText end)
    local reactionTweens={}
    local function styleReaction(immediate)
        for _,tween in ipairs(reactionTweens) do if tween.Cancel then tween:Cancel() end end;reactionTweens={}
        local color=reactionColor();local opacity=overlay.Reacted and 0.22 or overlay.Hovered and 0.38 or 0.6;local ink=overlay.Reacted and Theme.Text or Theme.SubText
        if immediate then reaction.BackgroundColor3=color;reactionBorder.Transparency=opacity;count.TextColor3=ink;return end
        for _,entry in ipairs({{reaction,{BackgroundColor3=color}},{reactionBorder,{Transparency=opacity}},{count,{TextColor3=ink}}}) do local tween=T(entry[1],0.16,entry[2]);reactionTweens[#reactionTweens+1]=tween;tween:Play() end
    end
    local progress=node("Frame",{Name="AnnouncementLifetime",Position=UDim2.new(0,14,1,-3),Size=UDim2.new(1,-28,0,2),BackgroundTransparency=0.22,ZIndex=3},card,"Accent");round(progress,1)
    local function animate(target,duration,properties,easing,direction) local tween=TweenService:Create(target,TweenInfo.new(duration,easing or Enum.EasingStyle.Quad,direction or Enum.EasingDirection.Out),properties);overlay._animations[#overlay._animations+1]=tween;tween:Play();return tween end
    local function stop()
        for _,tween in ipairs(overlay._animations) do if tween.Cancel then tween:Cancel() end end;overlay._animations={}
        if overlay._timer and task.cancel then pcall(task.cancel,overlay._timer) end;overlay._timer=nil
    end
    function overlay:Relayout()
        if self._destroyed or not self.Message then return end
        local viewport=layer.AbsoluteSize;if viewport.X<100 or viewport.Y<100 then viewport=Vector2.new(800,600) end
        local width=math.min(460,viewport.X-32);local portrait=viewport.Y<500 and 112 or 144
        local top=math.clamp(viewport.Y*0.065,24,62);local bodyTop=portrait+56
        local bounds=TextService:GetTextSize(self.Message.Text,15,Fonts.Regular,Vector2.new(math.max(80,width-48),100000))
        local bodyHeight=math.max(22,math.min(bounds.Y+4,math.max(48,viewport.Y-top-bodyTop-(self.Message.Emoji and 90 or 50))))
        self.Height=bodyTop+bodyHeight+(self.Message.Emoji and 68 or 30);self.Top=top
        card.Size=UDim2.fromOffset(width,self.Height)
        image.Size=UDim2.fromOffset(portrait,portrait);caption.Position=UDim2.fromOffset(16,portrait+19);caption.Size=UDim2.new(1,-32,0,14)
        scroll.Position=UDim2.fromOffset(24,bodyTop);scroll.Size=UDim2.new(1,-48,0,bodyHeight);scroll.CanvasSize=UDim2.fromOffset(0,bounds.Y+4);message.Size=UDim2.new(1,0,0,bounds.Y+4)
        reaction.Position=UDim2.new(0.5,0,0,bodyTop+bodyHeight+22);reaction.Visible=self.Message.Emoji~=nil and self.Message.Emoji~=""
        local number=math.clamp(TextService:GetTextSize(count.Text,11,Fonts.Bold,Vector2.new(200,20)).X,8,90);countPlate.Size=UDim2.fromOffset(number+6,22);reaction.Size=UDim2.fromOffset(math.max(84,54+number),34)
    end
    function overlay:Hide()
        if self._destroyed or not self.Message then return end
        stop();self.Message=nil;self._pending=nil;self._busy=false;self._serial=(self._serial or 0)+1;local serial=self._serial
        animate(card,0.32,{Position=UDim2.new(0.5,0,0,(self.Top or 30)-10),GroupTransparency=1},Enum.EasingStyle.Sine,Enum.EasingDirection.InOut);animate(scale,0.32,{Scale=0.99},Enum.EasingStyle.Sine,Enum.EasingDirection.InOut)
        self._timer=task.delay(0.34,function() if not self._destroyed and self._serial==serial then layer.Visible=false;self._timer=nil end end)
    end
    function overlay:Show(packet)
        if self._destroyed then return end
        if type(packet)~="table" then self:Hide();return end
        if type(packet.Text)~="string" or #packet.Text>4000 or not utf8.len(packet.Text) or not packet.Id or #tostring(packet.Id)>80 then return end
        local remaining=math.clamp(tonumber(packet.Remaining) or 0,0,86400);if remaining<=0 then self:Hide();return end
        local fresh=not self.Message or self.Message.Id~=packet.Id
        if fresh then self._pending=nil;self._busy=false end
        self.Message={Id=tostring(packet.Id),Text=packet.Text,Emoji=type(packet.Emoji)=="string" and packet.Emoji or nil}
        self._confirmedCount=math.clamp(math.floor(tonumber(packet.Count) or 0),0,1000000000);self._confirmedReacted=packet.Reacted==true
        self.Reacted=self._pending and self._pending.Enabled or self._confirmedReacted
        if self._pending then self.Reacted=self._pending.Enabled end
        local visibleCount=self._confirmedCount+(self.Reacted and 1 or 0)-(self._confirmedReacted and 1 or 0)
        message.Text=packet.Text;emoji.Text=self.Message.Emoji or "";count.Text=tostring(math.max(0,visibleCount));styleReaction(fresh);self:Relayout()
        if fresh then
            stop();self._serial=(self._serial or 0)+1;local serial=self._serial;layer.Visible=true;scroll.CanvasPosition=Vector2.new(0,0);card.Position=UDim2.new(0.5,0,0,self.Top-20);card.GroupTransparency=1;scale.Scale=0.975;progress.Size=UDim2.new(1,-28,0,2)
            animate(card,0.46,{Position=UDim2.new(0.5,0,0,self.Top)},Enum.EasingStyle.Quart)
            animate(card,0.32,{GroupTransparency=0},Enum.EasingStyle.Sine)
            animate(scale,0.46,{Scale=1},Enum.EasingStyle.Quart)
            animate(progress,remaining,{Size=UDim2.new(0,0,0,2)},Enum.EasingStyle.Linear)
            self._timer=task.delay(remaining,function() if not self._destroyed and self._serial==serial then self._timer=nil;self:Hide() end end)
        end
    end
    connect(reaction.MouseEnter,function() overlay.Hovered=true;styleReaction(false) end)
    connect(reaction.MouseLeave,function() overlay.Hovered=false;styleReaction(false);T(reactionScale,0.12,{Scale=1}):Play() end)
    connect(reaction.MouseButton1Click,function()
        if overlay._busy or not overlay.Message or not overlay.Message.Emoji or not chat._transport or not chat._transport.ReactAnnouncement then return end
        local id=overlay.Message.Id;local pending={Id=id,Enabled=not overlay.Reacted};overlay._pending=pending;overlay._busy=true;overlay.Reacted=pending.Enabled
        count.Text=tostring(math.max(0,(overlay._confirmedCount or 0)+(pending.Enabled and 1 or 0)-(overlay._confirmedReacted and 1 or 0)));styleReaction(false);overlay:Relayout()
        T(reactionScale,0.08,{Scale=0.98}):Play()
        task.delay(0.08,function() if not overlay._destroyed and overlay.Message and overlay.Message.Id==id then T(reactionScale,0.14,{Scale=1}):Play() end end)
        task.spawn(function()
            local ok,result=pcall(chat._transport.ReactAnnouncement,chat._transport,id,pending.Enabled)
            if overlay._destroyed or overlay._pending~=pending then return end
            overlay._pending=nil;overlay._busy=false
            if not ok or not result then overlay.Reacted=overlay._confirmedReacted;count.Text=tostring(overlay._confirmedCount or 0);styleReaction(false);overlay:Relayout() end
        end)
    end)
    connect(layer:GetPropertyChangedSignal("AbsoluteSize"),function() overlay:Relayout();if overlay.Message then card.Position=UDim2.new(0.5,0,0,overlay.Top) end end)
    function overlay:Destroy() if self._destroyed then return end;self._destroyed=true;stop();for _,tween in ipairs(reactionTweens) do if tween.Cancel then tween:Cancel() end end;layer:Destroy() end
    return overlay
end

function Library:_createPollOverlay(chat,bind,connect)
    local overlay={_destroyed=false,_busy=false,_collapsed=false,Rows={}}
    local function node(kind,props,parent,role)
        props.Parent=parent;props.BorderSizePixel=0
        local value=Create(kind,props);if role then bind(value,"BackgroundColor3",role) end;return value
    end
    local function round(value,radius) Create("UICorner",{CornerRadius=UDim.new(0,radius),Parent=value}) end
    local function text(parent,value,size,role)
        local label=node("TextLabel",{BackgroundTransparency=1,Text=value,TextSize=size,RichText=false,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=5},parent)
        bind(label,"TextColor3",role or "Text");bind(label,"Font","Medium",true);label:SetAttribute("DendriteNoTranslate",true);return label
    end
    local layer=node("Frame",{Name="GlobalPollOverlay",Visible=false,BackgroundTransparency=1,Size=UDim2.new(1,0,1,0),ZIndex=29990},self._rootGui or chat.Page._frame)
    local card=node("CanvasGroup",{Name="GlobalPoll",GroupTransparency=1,AnchorPoint=Vector2.new(1,1),Position=UDim2.new(1,-16,1,-16),ClipsDescendants=true,ZIndex=2},layer,"Panel");round(card,14)
    local stroke=Create("UIStroke",{Thickness=1,Transparency=0.3,Parent=card});bind(stroke,"Color","Stroke")
    node("ImageLabel",{BackgroundTransparency=1,Image="rbxassetid://86429033900670",ScaleType=Enum.ScaleType.Fit,Size=UDim2.fromOffset(40,40),Position=UDim2.fromOffset(8,4),ZIndex=4},card)
    local caption=text(card,"COMMUNITY POLL",11,"Accent");caption.Position=UDim2.fromOffset(56,9);caption.Size=UDim2.new(1,-100,0,16)
    local identity=text(card,"",9,"SubText");identity.Position=UDim2.fromOffset(56,27);identity.Size=UDim2.new(1,-100,0,12)
    local collapse=node("TextButton",{Text="−",AutoButtonColor=false,Size=UDim2.fromOffset(28,28),Position=UDim2.new(1,-38,0,10),TextSize=18,ZIndex=5},card,"Button");round(collapse,7);bind(collapse,"TextColor3","Text");bind(collapse,"Font","Medium",true)
    local scroll=node("ScrollingFrame",{Name="PollChoices",BackgroundTransparency=1,ScrollBarThickness=2,CanvasSize=UDim2.fromOffset(0,0),ScrollingDirection=Enum.ScrollingDirection.Y,ClipsDescendants=true,Position=UDim2.fromOffset(14,54),ZIndex=3},card);bind(scroll,"ScrollBarImageColor3","Accent")
    local question=text(scroll,"",15,"Text");question.TextWrapped=true;question.TextYAlignment=Enum.TextYAlignment.Top;bind(question,"Font","Bold",true)
    local footer=text(card,"Choose an option to vote",10,"SubText");footer.Position=UDim2.new(0,16,1,-29);footer.Size=UDim2.new(1,-104,0,18);footer.TextTruncate=Enum.TextTruncate.AtEnd
    local countdown=text(card,"",10,"SubText");countdown.TextXAlignment=Enum.TextXAlignment.Right;countdown.Position=UDim2.new(1,-84,1,-29);countdown.Size=UDim2.fromOffset(68,18)
    local progress=node("Frame",{Size=UDim2.new(1,0,0,2),Position=UDim2.new(0,0,1,-2),ZIndex=4},card,"Accent")
    local function updateFooter()
        if not overlay.Poll then return end
        footer.Text=overlay._busy and "Submitting vote…" or overlay._error or (overlay.Poll.Choice>0 and "Vote saved · Click another choice to change" or "Choose an option to vote")
    end
    for index=1,5 do
        local row={Index=index}
        row.Button=node("TextButton",{Name="PollOption"..index,Text="",AutoButtonColor=false,ClipsDescendants=true,ZIndex=4},scroll,"Button");round(row.Button,9)
        row.Fill=node("Frame",{BackgroundTransparency=0.85,Size=UDim2.new(0,0,1,0),ZIndex=4},row.Button,"Accent");round(row.Fill,9)
        row.Stroke=Create("UIStroke",{Thickness=1,Transparency=0.5,Parent=row.Button});bind(row.Stroke,"Color",function() return overlay.Poll and overlay.Poll.Choice==index and Theme.Accent or Theme.Stroke end)
        row.Label=text(row.Button,"",13,"Text");row.Label.TextWrapped=true;row.Label.Position=UDim2.fromOffset(12,6);bind(row.Label,"Font","Medium",true)
        row.Count=text(row.Button,"",10,"SubText");row.Count.TextXAlignment=Enum.TextXAlignment.Right;row.Count.Position=UDim2.new(1,-78,0,0);row.Count.Size=UDim2.new(0,66,1,0);row.Count.TextScaled=true;Create("UITextSizeConstraint",{MinTextSize=8,MaxTextSize=10,Parent=row.Count})
        overlay.Rows[index]=row
        connect(row.Button.MouseEnter,function() if not overlay._destroyed then T(row.Button,0.12,{BackgroundColor3=Theme.Button:Lerp(Theme.Text,0.045)}):Play() end end)
        connect(row.Button.MouseLeave,function() if not overlay._destroyed then T(row.Button,0.12,{BackgroundColor3=Theme.Button}):Play() end end)
        connect(row.Button.Activated,function()
            if overlay._destroyed or overlay._busy or not overlay.Poll or (overlay._deadline or 0)<=os.clock() or overlay.Poll.Choice==index or not chat._transport or not chat._transport.VotePoll then return end
            local id=overlay.Poll.Id;overlay._busy=true;overlay._error=nil;updateFooter()
            task.spawn(function()
                local ok,result=pcall(chat._transport.VotePoll,chat._transport,id,index)
                if overlay._destroyed or not overlay.Poll or overlay.Poll.Id~=id then return end
                overlay._busy=false;if not ok or not result then overlay._error="Vote not sent. Please try again." end;updateFooter()
            end)
        end)
    end
    function overlay:Relayout()
        if self._destroyed or not self.Poll then return end
        local viewport=layer.AbsoluteSize;if viewport.X<100 or viewport.Y<100 then viewport=Vector2.new(800,600) end
        local width=math.min(420,viewport.X-24);local inner=width-28
        local qBounds=TextService:GetTextSize(self.Poll.Question,15,Fonts.Bold,Vector2.new(math.max(40,inner-4),10000))
        local y=qBounds.Y+14;question.Size=UDim2.new(1,-4,0,qBounds.Y+2)
        for index,row in ipairs(self.Rows) do
            local option=self.Poll.Options[index];row.Button.Visible=option~=nil
            if option then
                local bounds=TextService:GetTextSize(row.Label.Text,13,Fonts.Medium,Vector2.new(math.max(30,inner-100),10000));local height=math.max(46,bounds.Y+16)
                row.Button.Position=UDim2.fromOffset(0,y);row.Button.Size=UDim2.new(1,-4,0,height);row.Label.Size=UDim2.new(1,-94,1,-12);y=y+height+8
            end
        end
        local height=self._collapsed and 50 or math.min(y+92,math.max(130,viewport.Y*0.72))
        card.Size=UDim2.fromOffset(width,height);scroll.Size=UDim2.new(1,-28,0,math.max(20,height-92));scroll.CanvasSize=UDim2.fromOffset(0,y)
        scroll.Visible=not self._collapsed;footer.Visible=not self._collapsed;countdown.Visible=not self._collapsed;progress.Visible=not self._collapsed;collapse.Text=self._collapsed and "+" or "−"
    end
    function overlay:Hide()
        self.Poll=nil;self._busy=false;layer.Visible=false;card.GroupTransparency=1
    end
    function overlay:Show(packet)
        if self._destroyed then return end
        if type(packet)~="table" then self:Hide();return end
        if type(packet.Id)~="string" or #packet.Id>30 or type(packet.Question)~="string" or #packet.Question>1200 or type(packet.Options)~="table" or #packet.Options<2 or #packet.Options>5 then return end
        for _,option in ipairs(packet.Options) do if type(option.Text)~="string" or #option.Text>400 then return end end
        local remaining=math.clamp(tonumber(packet.Remaining) or 0,0,86400);if remaining<=0 then self:Hide();return end
        local fresh=not self.Poll or self.Poll.Id~=packet.Id
        self.Poll={Id=packet.Id,Question=packet.Question,Options=packet.Options,Choice=math.clamp(math.floor(tonumber(packet.Choice) or 0),0,#packet.Options),Total=math.max(0,tonumber(packet.Total) or 0)}
        self._deadline=os.clock()+remaining;self._duration=math.max(1,((tonumber(packet.ExpiresAt) or 0)-(tonumber(packet.CreatedAt) or 0))/1000)
        if fresh then self._busy=false;self._collapsed=false;self._error=nil;scroll.CanvasPosition=Vector2.new(0,0) end
        question.Text=packet.Question;identity.Text=packet.Id
        for index,row in ipairs(self.Rows) do
            local option=packet.Options[index]
            if option then
                local selected=self.Poll.Choice==index;local count=math.max(0,tonumber(option.Count) or 0);local ratio=self.Poll.Total>0 and math.clamp(count/self.Poll.Total,0,1) or 0
                row.Label.Text=(selected and "✓  " or "")..option.Text;row.Count.Text=tostring(count).." · "..tostring(math.floor(ratio*100+0.5)).."%"
                row.Stroke.Color=selected and Theme.Accent or Theme.Stroke;row.Stroke.Transparency=selected and 0.1 or 0.5
                if row.Tween then row.Tween:Cancel() end;row.Tween=T(row.Fill,0.22,{Size=UDim2.new(ratio,0,1,0)});row.Tween:Play()
            end
        end
        updateFooter();self:Relayout();layer.Visible=true
        if fresh then card.GroupTransparency=1;card.Position=UDim2.new(1,-12,1,0);T(card,0.3,{GroupTransparency=0,Position=UDim2.new(1,-12,1,-12)}):Play() end
    end
    connect(collapse.Activated,function() overlay._collapsed=not overlay._collapsed;overlay:Relayout() end)
    connect(layer:GetPropertyChangedSignal("AbsoluteSize"),function() overlay:Relayout() end)
    overlay._clock=task.spawn(function()
        while not overlay._destroyed do
            if overlay.Poll then
                local left=math.max(0,(overlay._deadline or 0)-os.clock());local seconds=math.ceil(left)
                countdown.Text=seconds>=3600 and string.format("%dh %02dm",math.floor(seconds/3600),math.floor(seconds%3600/60)) or string.format("%d:%02d",math.floor(seconds/60),seconds%60)
                progress.Size=UDim2.new(math.clamp(left/(overlay._duration or 1),0,1),0,0,2)
                if left<=0 then overlay:Hide() end
            end
            task.wait(0.25)
        end
    end)
    function overlay:Destroy()
        if self._destroyed then return end;self._destroyed=true
        if self._clock and task.cancel then pcall(task.cancel,self._clock) end
        for _,row in ipairs(self.Rows) do if row.Tween then row.Tween:Cancel() end end
        layer:Destroy()
    end
    return overlay
end

function Library:_createGlobalChat(window, category, options)
    local supplied = options or {}
    options = table.clone(self.GlobalChatSettings or {})
    for key,value in pairs(supplied) do options[key]=value end
    if options.Preview == true and supplied.Endpoint == nil and supplied.Transport == nil then options.Endpoint=nil end
    local Players = SRV("Players")
    assert(type(category) == "table" and type(category.AddSection) == "function", "AddGlobalChat expects a category created with Window:AddCategory")
    local page = category:AddSection({Name = tostring(options.Label or "Global Chat"), Columns = 1})
    for _, column in ipairs(page._columnsFrames or {}) do column:Destroy() end
    page._columnsFrames = {}
    local chat = {Page = page, _messages = {}, _ids = {}, _connections = {}, _generation = 0, _status = "Preview", _destroyed = false}
    local limit = math.clamp(math.floor(tonumber(options.MaxMessages or options.MessageHistoryLimit) or 60), 2, 300)
    local maxLength = math.clamp(math.floor(tonumber(options.MaxLength) or 1000), 1, 2000)
    local bindings = setmetatable({}, {__mode = "k"})
    local slowmode = math.clamp(tonumber(options.Slowmode) or 1, 0, 3600)
    local rows, order, lastSend = {}, 0, -math.huge
    local blocked={}
    local deletedIds,deletedOrder={},{}
    local notificationIds,notificationOrder={},{}
    chat.NotifySoundEnabled=options.NotifySound~=false
    function chat:ShowAnnouncement(packet)
        if self._destroyed then return end
        if not self._announcementOverlay and type(packet)=="table" then self._announcementOverlay=Library:_createAnnouncementOverlay(self,self._announcementBind,self._announcementConnect) end
        if self._announcementOverlay then self._announcementOverlay:Show(packet) end
    end
    function chat:ShowPoll(packet)
        if self._destroyed then return end
        if not self._pollOverlay and type(packet)=="table" then self._pollOverlay=Library:_createPollOverlay(self,self._announcementBind,self._announcementConnect) end
        if self._pollOverlay then self._pollOverlay:Show(packet) end
    end
    function chat:IsVisible()
        if self._destroyed or not page._frame.Visible or category._container and not category._container.Visible then return false end
        if Library._rootFrame and not Library._rootFrame.Visible then return false end
        local node=page._frame
        while node do
            if node:IsA("GuiObject") and not node.Visible or node:IsA("ScreenGui") and node.Enabled==false then return false end
            node=node.Parent
        end
        return true
    end
    local function senderKey(message) return tostring(message.SenderId or message.UserId) end
    local owner = self
    local function connect(signal, callback)
        local connection = signal:Connect(callback)
        chat._connections[#chat._connections + 1] = connection
        return connection
    end
    local function bind(node, property, role, font)
        bindings[node] = bindings[node] or {}
        bindings[node][property] = {role, font}
        node[property] = font and Fonts[role] or type(role) == "function" and role() or Theme[role]
        return node
    end
    local function element(kind, props, parent, color)
        props.Parent = parent
        props.BorderSizePixel = 0
        local node = Create(kind, props)
        if color then bind(node, "BackgroundColor3", color) end
        return node
    end
    chat._announcementBind=bind;chat._announcementConnect=connect
    local function label(parent, text, position, size, role, font, textSize)
        local node = element("TextLabel", {BackgroundTransparency = 1, Text = text, Position = position, Size = size,
            TextSize = textSize or 13, TextXAlignment = Enum.TextXAlignment.Left, RichText = false}, parent)
        bind(node, "TextColor3", role or "Text")
        bind(node, "Font", font or "Regular", true)
        return node
    end
    local function corner(node, radius) Create("UICorner", {CornerRadius = UDim.new(0, radius or 6), Parent = node}) end
    local function stroke(node)
        local line = Create("UIStroke", {Thickness = 1, Transparency = 0.35, Parent = node})
        bind(line, "Color", "Stroke")
        return line
    end
    local root = element("Frame", {Name = "DendriteGlobalChat", BackgroundTransparency = 1, Size = UDim2.new(1,-8,1,-4), Position = UDim2.fromOffset(4,2), ClipsDescendants = true}, page._frame, "Bg")
    root:SetAttribute("DendriteNoBgImage", true)
    local history = element("ScrollingFrame", {Name = "Messages", BackgroundTransparency = 1, Position = UDim2.fromOffset(8,8), Size = UDim2.new(1,-16,1,-16),
        CanvasSize = UDim2.fromOffset(0,0), ScrollBarThickness = 2, ScrollBarImageTransparency = 0.25, ScrollingDirection = Enum.ScrollingDirection.Y}, root)
    bind(history, "ScrollBarImageColor3", "Scrollbar")
    local layout = Create("UIListLayout", {Padding = UDim.new(0,10), SortOrder = Enum.SortOrder.LayoutOrder, Parent = history})
    Create("UIPadding", {PaddingLeft = UDim.new(0,4), PaddingRight = UDim.new(0,4), PaddingTop = UDim.new(0,4), PaddingBottom = UDim.new(0,8), Parent = history})
    local scrollRequested = false
    local historyBottomPadding,requestScrollBottom=56,nil
    local short, hint
    local typingLabel=label(root,"",UDim2.new(0,24,1,-69),UDim2.new(1,-32,0,18),"SubText","Regular",11)
    typingLabel.Name="TypingIndicator"
    typingLabel.TextTruncate=Enum.TextTruncate.AtEnd
    typingLabel.TextXAlignment=Enum.TextXAlignment.Left
    typingLabel.Visible=false
    typingLabel:SetAttribute("DendriteNoTranslate",true)
    local replyLabel=label(root,"",UDim2.new(0,24,1,-69),UDim2.new(1,-62,0,18),"Accent","Medium",11)
    replyLabel.Name="ReplyingTo";replyLabel.Visible=false;replyLabel.TextTruncate=Enum.TextTruncate.AtEnd
    replyLabel:SetAttribute("DendriteNoTranslate",true)
    local replyCancel=element("TextButton",{Name="CancelReply",Text="×",TextSize=16,AutoButtonColor=false,BackgroundTransparency=1,
        Visible=false,Position=UDim2.new(1,-42,1,-70),Size=UDim2.fromOffset(20,20)},root)
    bind(replyCancel,"TextColor3","SubText");bind(replyCancel,"Font","Medium",true)
    local footerActive
    local function fitFooter()
        local active=typingLabel.Visible or replyLabel.Visible or hint and hint.Text~="" or false
        if footerActive==active then return end
        footerActive=active
        local atBottom=history.CanvasPosition.Y+history.AbsoluteSize.Y>=layout.AbsoluteContentSize.Y+historyBottomPadding-48
        historyBottomPadding=active and 80 or 56
        history.CanvasSize=UDim2.fromOffset(0,layout.AbsoluteContentSize.Y+historyBottomPadding)
        if atBottom then scrollRequested=true;if requestScrollBottom then requestScrollBottom() end end
    end
    connect(typingLabel:GetPropertyChangedSignal("Visible"),fitFooter)
    connect(replyLabel:GetPropertyChangedSignal("Visible"),fitFooter)
    fitFooter()
    function chat:SetReply(message)
        self._replyTarget=message and message.Id and table.clone(message) or nil
        local target=self._replyTarget
        replyLabel.Text=target and ("Replying to "..(blocked[senderKey(target)] and "Blocked User" or target.DisplayName or "Hidden User").." · "..(blocked[senderKey(target)] and "Blocked user message" or short(target.Text or "",70) or "")):gsub("\n"," ") or ""
        replyLabel.Visible=target~=nil and (not hint or hint.Text=="")
        replyCancel.Visible=replyLabel.Visible
        typingLabel.Visible=not target and typingLabel.Text~="" and (not hint or hint.Text=="")
    end
    connect(replyCancel.MouseButton1Click,function() chat:SetReply(nil) end)
    connect(replyCancel.MouseEnter,function() bind(replyCancel,"TextColor3","Accent") end)
    connect(replyCancel.MouseLeave,function() bind(replyCancel,"TextColor3","SubText") end)
    local typingVersion=0
    function chat:SetTypingUsers(users)
        self._typingUsers=users
        typingVersion=typingVersion+1
        local version=typingVersion
        local names={}
        local seen={}
        for _,user in ipairs(type(users)=="table" and users or {}) do
            if type(user)=="table" and user.SenderId~=self._viewerId then
                local name=blocked[senderKey(user)] and "Blocked User" or user.Hidden==true and "Hidden User" or short(user.DisplayName or user.Username,48)
                local id=user.SenderId or user.UserId
                if name and id and not seen[id] then seen[id]=true;names[#names+1]=name end
            end
        end
        local text=#names>2 and "Several people are typing" or #names==2 and (names[1].." and "..names[2].." are typing") or #names==1 and (names[1].." is typing") or nil
        typingLabel.Visible=text~=nil and not self._replyTarget and (not hint or hint.Text=="")
        if not text then typingLabel.Text="";return end
        local tick=0
        local function animate()
            if self._destroyed or typingVersion~=version then return end
            tick=tick%3+1
            typingLabel.Text=text..string.rep(".",tick)
            task.delay(0.35,animate)
        end
        animate()
    end
    local composerShadow=element("Frame",{Name="ComposerShadow",BackgroundTransparency=0.55,AnchorPoint=Vector2.new(0,1),Position=UDim2.new(0,21,1,-7),Size=UDim2.new(1,-42,0,38)},root,"Bg")
    corner(composerShadow,18);composerShadow:SetAttribute("DendriteNoBgImage",true)
    local composer = element("Frame", {Name = "ChatComposer", AnchorPoint = Vector2.new(0,1), Position = UDim2.new(0,24,1,-10), Size = UDim2.new(1,-48,0,36),BackgroundTransparency=0.06}, root, "Panel")
    corner(composer, 18)
    composer:SetAttribute("DendriteNoBgImage",true)
    window._mascotTargets=window._mascotTargets or {}
    local mascotDock={Frame=composer,Kind="composer"}
    window._mascotTargets[#window._mascotTargets+1]={Frame=root,Kind="chat"}
    window._mascotTargets[#window._mascotTargets+1]=mascotDock
    window._mascotDefault=window._mascotDefault or mascotDock
    local composerStroke = stroke(composer)
    composerStroke.Transparency = 0.6
    composerStroke.Enabled=true
    local inputViewport=element("Frame",{Name="MessageInputViewport",BackgroundTransparency=1,ClipsDescendants=true,
        Position=UDim2.fromOffset(44,4),Size=UDim2.new(1,-95,0,28)},composer)
    local input = element("TextBox", {Name = "MessageInput", BackgroundTransparency = 1, Text = "", PlaceholderText = "Message...", ClearTextOnFocus = false,
        MultiLine = false, TextWrapped = false, TextScaled = false, ClipsDescendants = true, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center,
        Position = UDim2.fromOffset(0,0), Size = UDim2.new(1,0,1,0)}, inputViewport)
    bind(input, "TextColor3", "Text"); bind(input, "PlaceholderColor3", "SubText"); bind(input, "Font", "Regular", true)
    input:SetAttribute("DendriteNoTranslate", true)
    chat.HiddenMode=false
    local settingsButton=element("TextButton",{Name="ChatSettings",Text="",AutoButtonColor=false,BackgroundTransparency=1,
        Position=UDim2.fromOffset(6,2),Size=UDim2.fromOffset(30,32)},composer)
    for i=1,3 do
        local dot=element("Frame",{BorderSizePixel=0,Position=UDim2.fromOffset(6+(i-1)*6,15),Size=UDim2.fromOffset(3,3)},settingsButton,"SubText")
        corner(dot,2)
    end
    local settingsMenu=element("Frame",{Name="ChatSettingsMenu",Visible=false,Position=UDim2.new(0,12,1,-158),Size=UDim2.fromOffset(230,98),ZIndex=30},root,"Panel")
    corner(settingsMenu,9);stroke(settingsMenu)
    local settingsTitle=label(settingsMenu,"Chat settings",UDim2.fromOffset(12,7),UDim2.new(1,-24,0,16),"SubText","Medium",11)
    settingsTitle.ZIndex=31
    local hiddenButton=element("TextButton",{Name="HiddenModeToggle",Text="",AutoButtonColor=false,BackgroundTransparency=1,
        Position=UDim2.fromOffset(6,29),Size=UDim2.new(1,-12,0,30),ZIndex=31},settingsMenu)
    local hiddenLabel=label(hiddenButton,"Hidden Mode",UDim2.fromOffset(6,0),UDim2.new(1,-52,1,0),"Text","Medium",12);hiddenLabel.ZIndex=32
    local hiddenState=label(hiddenButton,"Off",UDim2.new(1,-38,0,0),UDim2.fromOffset(32,30),"SubText","Medium",11);hiddenState.ZIndex=32
    hiddenState.TextXAlignment=Enum.TextXAlignment.Center
    function chat:SetHiddenMode(enabled)
        self._configHiddenWanted=nil
        if enabled and self._serverHiddenMode==false then
            enabled=false
            if self._showHint then self._showHint("Hidden Mode is currently disabled") end
        end
        self.HiddenMode=enabled==true
        hiddenState.Text=self.HiddenMode and "On" or "Off"
        bind(hiddenState,"TextColor3",self.HiddenMode and "Accent" or "SubText")
        if self._transport and type(self._transport.SetTyping)=="function" then self._transport:SetTyping(false,self.HiddenMode) end
    end
    function chat:SetServerSettings(value)
        if type(value)~="table" or type(value.Version)~="number" or type(value.Revision)~="number" or type(value.Slowmode)~="number" or type(value.HiddenMode)~="boolean" then return end
        if self._serverVersion and value.Version<self._serverVersion then return end
        self._serverVersion=value.Version
        if self._chatRevision and value.Revision>self._chatRevision then self:Clear();self:SetReply(nil) end
        self._chatRevision=value.Revision
        slowmode=math.clamp(value.Slowmode,0,3600)
        self._serverHiddenMode=value.HiddenMode
        if self._configHiddenWanted~=nil then local desired=self._configHiddenWanted;self._configHiddenWanted=nil;self:SetHiddenMode(desired and value.HiddenMode)
        elseif not value.HiddenMode and self.HiddenMode then self:SetHiddenMode(false) end
    end
    local soundButton=element("TextButton",{Name="NotifySoundToggle",Text="",AutoButtonColor=false,BackgroundTransparency=1,Position=UDim2.fromOffset(6,61),Size=UDim2.new(1,-12,0,30),ZIndex=31},settingsMenu)
    corner(soundButton,5)
    local soundLabel=label(soundButton,"Notify Sound",UDim2.fromOffset(6,0),UDim2.new(1,-52,1,0),"Text","Medium",12);soundLabel.ZIndex=32
    local soundState=label(soundButton,chat.NotifySoundEnabled and "On" or "Off",UDim2.new(1,-38,0,0),UDim2.fromOffset(32,30),"Accent","Medium",11);soundState.ZIndex=32;soundState.TextXAlignment=Enum.TextXAlignment.Center
    function chat:SetNotifySound(enabled)
        self.NotifySoundEnabled=enabled==true
        soundState.Text=self.NotifySoundEnabled and "On" or "Off"
        bind(soundState,"TextColor3",self.NotifySoundEnabled and "Accent" or "SubText")
    end
    connect(soundButton.MouseButton1Click,function() chat:SetNotifySound(not chat.NotifySoundEnabled) end)
    connect(soundButton.MouseEnter,function() soundButton.BackgroundTransparency=0.1;bind(soundButton,"BackgroundColor3","Hover") end)
    connect(soundButton.MouseLeave,function() soundButton.BackgroundTransparency=1;bind(soundButton,"BackgroundColor3","Panel") end)
    chat.AdminBadge=true
    local adminBadge=element("TextButton",{Name="AdminBadgeToggle",Visible=false,Text="",TextSize=12,AutoButtonColor=false,BackgroundTransparency=1,Position=UDim2.fromOffset(6,93),Size=UDim2.new(1,-12,0,30),ZIndex=31},settingsMenu)
    corner(adminBadge,5)
    local badgeLabel=label(adminBadge,"Admin Badge",UDim2.fromOffset(6,0),UDim2.new(1,-52,1,0),"Text","Medium",12);badgeLabel.Name="AdminBadgeLabel";badgeLabel.ZIndex=32
    local badgeState=label(adminBadge,"On",UDim2.new(1,-38,0,0),UDim2.fromOffset(32,30),"Accent","Medium",11);badgeState.Name="AdminBadgeState";badgeState.ZIndex=32;badgeState.TextXAlignment=Enum.TextXAlignment.Center
    function chat:SetAdmin(enabled)
        self.IsAdmin=enabled==true;adminBadge.Visible=self.IsAdmin
        if self.IsAdmin and self._configBadgeWanted~=nil then local desired=self._configBadgeWanted;self._configBadgeWanted=nil;self:SetAdminBadge(desired) end
        settingsMenu.Size=UDim2.fromOffset(230,self.IsAdmin and 130 or 98);settingsMenu.Position=UDim2.new(0,12,1,self.IsAdmin and -190 or -158)
    end
    function chat:SetAdminBadge(enabled,sync)
        self.AdminBadge=enabled==true;badgeState.Text=self.AdminBadge and "On" or "Off";bind(badgeState,"TextColor3",self.AdminBadge and "Accent" or "SubText")
        if self._transport then self._transport.AdminBadge=self.AdminBadge end
        if self.ApplyBadgeUpdates then local updates={};for _,row in ipairs(rows) do if row.Own then updates[#updates+1]={Id=row.Message.Id,Admin=self.AdminBadge and self.IsAdmin==true} end end;self:ApplyBadgeUpdates(updates) end
        if sync==false or not self._transport or type(self._transport.Admin)~="function" then return end
        self._badgeVersion=(self._badgeVersion or 0)+1
        if self._badgeSyncing then return end
        self._badgeSyncing=true
        task.spawn(function()
            while not self._destroyed do
                local version=self._badgeVersion;local enabled=self.AdminBadge
                local ok,result=pcall(self._transport.Admin,self._transport,"badge",{enabled=enabled})
                if self._destroyed then break end
                if version==self._badgeVersion then if not ok or not result then transientHint("Badge setting could not update") end;break end
            end
            self._badgeSyncing=false
        end)
    end
    connect(adminBadge.MouseButton1Click,function() chat:SetAdminBadge(not chat.AdminBadge) end)
    connect(adminBadge.MouseEnter,function() adminBadge.BackgroundTransparency=0.1;bind(adminBadge,"BackgroundColor3","Hover") end)
    connect(adminBadge.MouseLeave,function() adminBadge.BackgroundTransparency=1 end)
    function chat:ApplyConfig(value)
        if type(value)~="table" then return end
        if type(value.HiddenMode)=="boolean" then
            local desired=value.HiddenMode
            self:SetHiddenMode(desired and self._serverHiddenMode==true)
            if desired and self._serverHiddenMode==nil then self._configHiddenWanted=true end
        end
        if type(value.NotifySound)=="boolean" then self:SetNotifySound(value.NotifySound) end
        if type(value.AdminBadge)=="boolean" then
            if self.IsAdmin then self:SetAdminBadge(value.AdminBadge)
            else self._configBadgeWanted=value.AdminBadge;self:SetAdminBadge(value.AdminBadge,false) end
        end
    end
    local profilePanel=element("Frame",{Name="AdminProfile",Visible=false,Active=true,AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(0.5,0,0.5,0),Size=UDim2.new(1,-40,0,338),ZIndex=60},root,"Panel")
    corner(profilePanel,13);local profileOutline=stroke(profilePanel);profileOutline.Transparency=0.35
    Create("UISizeConstraint",{MaxSize=Vector2.new(420,338),Parent=profilePanel})
    local profileScale=Create("UIScale",{Scale=1,Parent=profilePanel})
    local profileHeader=element("Frame",{Position=UDim2.fromOffset(12,12),Size=UDim2.new(1,-24,0,94),ZIndex=61},profilePanel,function() return Theme.Panel:Lerp(Theme.Accent,0.045) end);corner(profileHeader,10)
    local avatarRim=element("Frame",{Position=UDim2.fromOffset(24,26),Size=UDim2.fromOffset(64,64),ZIndex=62},profilePanel,"Panel");corner(avatarRim,32);local rim=stroke(avatarRim);bind(rim,"Color","Accent");rim.Transparency=0.5
    local profileAvatar=element("ImageLabel",{BackgroundTransparency=1,Position=UDim2.fromOffset(28,30),Size=UDim2.fromOffset(56,56),ZIndex=63},profilePanel);corner(profileAvatar,28)
    local profileCaption=label(profilePanel,"USER PROFILE",UDim2.fromOffset(104,21),UDim2.new(1,-150,0,13),"SubText","Medium",9);profileCaption.ZIndex=62
    local profileName=label(profilePanel,"User profile",UDim2.fromOffset(104,38),UDim2.new(1,-148,0,23),"Accent","Medium",16);profileName.ZIndex=62;profileName.TextTruncate=Enum.TextTruncate.AtEnd
    local profileDetails=label(profilePanel,"",UDim2.fromOffset(104,66),UDim2.new(1,-128,0,34),"SubText","Regular",11);profileDetails.ZIndex=62;profileDetails.TextWrapped=true;profileDetails.TextYAlignment=Enum.TextYAlignment.Top
    local profileClose=element("TextButton",{Text="×",TextSize=20,AutoButtonColor=false,BackgroundTransparency=1,Position=UDim2.new(1,-40,0,17),Size=UDim2.fromOffset(26,26),ZIndex=63},profilePanel);bind(profileClose,"TextColor3","SubText");corner(profileClose,6)
    local gameCard=element("Frame",{Position=UDim2.fromOffset(16,118),Size=UDim2.new(1,-32,0,56),ZIndex=61},profilePanel,"Button");corner(gameCard,8)
    local gameCaption=label(gameCard,"CURRENT GAME",UDim2.fromOffset(12,7),UDim2.new(1,-24,0,13),"SubText","Medium",9);gameCaption.ZIndex=62
    local profileGame=label(gameCard,"",UDim2.fromOffset(12,25),UDim2.new(1,-24,0,20),"Text","Medium",13);profileGame.Name="ProfileGame";profileGame.ZIndex=62;profileGame.TextTruncate=Enum.TextTruncate.AtEnd
    local moderationCaption=label(profilePanel,"CHAT MODERATION",UDim2.fromOffset(20,190),UDim2.new(1,-40,0,14),"SubText","Medium",9);moderationCaption.ZIndex=61
    local durationInput=element("TextBox",{Name="TimeoutDuration",Text="",PlaceholderText="Duration - 1s / 1m / 1h / 1d",TextSize=12,ClearTextOnFocus=false,Position=UDim2.fromOffset(16,216),Size=UDim2.new(1,-32,0,34),ZIndex=61},profilePanel,"Button");corner(durationInput,7);bind(durationInput,"TextColor3","Text");bind(durationInput,"PlaceholderColor3","SubText");bind(durationInput,"Font","Regular",true)
    local timeoutButton=element("TextButton",{Name="ProfileTimeout",Text="Timeout user",TextSize=12,AutoButtonColor=false,Position=UDim2.fromOffset(16,260),Size=UDim2.new(1,-32,0,36),ZIndex=61},profilePanel,"Button");corner(timeoutButton,7);bind(timeoutButton,"TextColor3","Accent");bind(timeoutButton,"Font","Medium",true)
    local profileStatus=label(profilePanel,"",UDim2.fromOffset(20,306),UDim2.new(1,-40,0,17),"SubText","Regular",10);profileStatus.Name="ProfileStatus";profileStatus.ZIndex=61
    local function timeoutState(seconds)
        chat._profileTimeoutUntil=os.clock()+math.max(0,tonumber(seconds) or 0)
        timeoutButton.Text=seconds>0 and "Untimeout user" or "Timeout user"
        durationInput.TextEditable=seconds<=0;durationInput.Text="";durationInput.PlaceholderText=seconds>0 and ("Timeout active - "..math.ceil(seconds).."s remaining") or "Duration - 1s / 1m / 1h / 1d"
    end
    connect(profileClose.MouseButton1Click,function() profilePanel.Visible=false;chat._profileRequest=(chat._profileRequest or 0)+1 end)
    connect(profileClose.MouseEnter,function() profileClose.BackgroundTransparency=0.15;bind(profileClose,"BackgroundColor3","Hover") end)
    connect(profileClose.MouseLeave,function() profileClose.BackgroundTransparency=1 end)
    connect(timeoutButton.MouseEnter,function() bind(timeoutButton,"BackgroundColor3","Hover") end)
    connect(timeoutButton.MouseLeave,function() bind(timeoutButton,"BackgroundColor3","Button") end)
    function chat:OpenProfile(id)
        if not self.IsAdmin or not self._transport or not self._transport.Admin then return end
        self._profileRequest=(self._profileRequest or 0)+1;local request=self._profileRequest;self._profileMessage=id;self._profileLoaded=false;self._profileBusy=false
        profilePanel.Visible=true;profileScale.Scale=0.96;profilePanel.Position=UDim2.new(0.5,0,0.5,8);T(profileScale,0.18,{Scale=1}):Play();T(profilePanel,0.18,{Position=UDim2.new(0.5,0,0.5,0)}):Play()
        profileName.Text="Loading...";profileDetails.Text="";profileGame.Text="Loading...";profileStatus.Text="";profileAvatar.Image="";timeoutState(0)
        task.spawn(function()
            local ok,result=pcall(self._transport.Admin,self._transport,"profile",{id=tostring(id)})
            if self._destroyed or self._profileRequest~=request then return end
            if not ok or not result or type(result.profile)~="table" then profileName.Text="Profile unavailable";profileGame.Text="Not available";return end
            local user=result.profile;self._profileLoaded=true;profileName.Text=tostring(user.DisplayName or user.Username);profileAvatar.Image="rbxthumb://type=AvatarHeadShot&id="..tostring(user.UserId).."&w=150&h=150"
            profileDetails.Text="@"..tostring(user.Username).."\nUser ID - "..tostring(user.UserId)
            profileGame.Text=user.Game and tostring(user.Game.Name or user.Game.PlaceId or "Unknown") or "Not available"
            timeoutState(tonumber(user.TimeoutRemaining) or 0)
        end)
    end
    connect(timeoutButton.MouseButton1Click,function()
        if not chat._profileLoaded or chat._profileBusy then return end
        local removing=(chat._profileTimeoutUntil or 0)>os.clock()
        local value=durationInput.Text:match("^%s*(.-)%s*$")
        if not removing and not value:match("^[1-9]%d*[smhd]$") then timeoutState(0);profileStatus.Text="Use a number and s, m, h or d";return end
        local id,request=chat._profileMessage,chat._profileRequest;chat._profileBusy=true;profileStatus.Text=removing and "Removing timeout..." or "Applying timeout..."
        task.spawn(function()
            local ok,result=pcall(chat._transport.Admin,chat._transport,removing and "untimeout" or "timeout",{id=tostring(id),duration=not removing and value or nil})
            if chat._destroyed or chat._profileRequest~=request then return end
            chat._profileBusy=false
            if ok and result then timeoutState(removing and 0 or math.max(1,((tonumber(result.expires) or os.time()*1000)-os.time()*1000)/1000));profileStatus.Text=removing and "Timeout removed" or "User timed out - "..value
            else profileStatus.Text="Could not update timeout - Try again" end
        end)
    end)
    local settingsHovered=false
    local function styleSettingsButton()
        bind(settingsButton,"BackgroundColor3",settingsMenu.Visible and "Button" or "Hover")
        T(settingsButton,0.12,{BackgroundTransparency=(settingsMenu.Visible or settingsHovered) and 0.1 or 1}):Play()
        for _,dot in ipairs(settingsButton:GetChildren()) do if dot:IsA("Frame") then bind(dot,"BackgroundColor3",settingsMenu.Visible and "Accent" or "SubText") end end
    end
    corner(settingsButton,6)
    settingsMenu.Active=true
    connect(settingsButton.MouseEnter,function() settingsHovered=true;styleSettingsButton() end)
    connect(settingsButton.MouseLeave,function() settingsHovered=false;styleSettingsButton() end)
    connect(settingsMenu:GetPropertyChangedSignal("Visible"),function()
        if settingsMenu.Visible then
            for _,row in ipairs(rows) do if row.More then row.More.Visible=false end;if row.Menu then row.Menu.Visible=false end end
        end
        styleSettingsButton()
    end)
    connect(settingsButton.MouseButton1Click,function() settingsMenu.Visible=not settingsMenu.Visible end)
    connect(hiddenButton.MouseButton1Click,function() chat:SetHiddenMode(not chat.HiddenMode) end)
    connect(hiddenButton.MouseEnter,function() hiddenButton.BackgroundTransparency=0.1;bind(hiddenButton,"BackgroundColor3","Hover") end)
    connect(hiddenButton.MouseLeave,function() hiddenButton.BackgroundTransparency=1;bind(hiddenButton,"BackgroundColor3","Panel") end)
    corner(hiddenButton,5)
    connect(input.Focused,function() settingsMenu.Visible=false end)
    connect(page._frame:GetPropertyChangedSignal("Visible"),function()
        if not page._frame.Visible then
            settingsMenu.Visible=false
            for _,row in ipairs(rows) do if row.Menu then row.Menu.Visible=false end end
        end
    end)
    local send = element("TextButton", {Name = "SendMessage", AutoButtonColor = false, BackgroundTransparency = 1, Text = "", Position = UDim2.new(1,-40,0,2), Size = UDim2.fromOffset(32,32)}, composer, "Accent")
    corner(send, 9)
    local sendStroke = stroke(send)
    sendStroke.Transparency = 0.8
    local sendGlyph = element("Frame", {Name = "DendriteSendGlyph", BackgroundTransparency = 1, Size = UDim2.fromOffset(24,24), Position = UDim2.fromOffset(4,4)}, send)
    local glyphScale = Create("UIScale", {Scale=1,Parent=sendGlyph})
    local glyphParts = {}
    local hovered = false
    local function trace(x1,y1,x2,y2)
        local dx, dy = x2-x1, y2-y1
        local line = element("Frame", {AnchorPoint = Vector2.new(0.5,0.5), Position = UDim2.fromOffset((x1+x2)/2,(y1+y2)/2),
            Size = UDim2.fromOffset(math.sqrt(dx*dx+dy*dy),1.3), Rotation = math.deg(math.atan2(dy,dx)), BackgroundTransparency = 0.5}, sendGlyph,"Accent")
        corner(line,1); glyphParts[#glyphParts+1]=line
    end
    local function terminal(x,y,size,rotation)
        local part=element("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(size,size),Rotation=rotation or 0,BackgroundTransparency=0.5},sendGlyph,"Accent")
        corner(part,0.7); glyphParts[#glyphParts+1]=part
    end
    trace(3.5,5.5,8,5.5); trace(8,5.5,13,12)
    trace(3.5,12,18.5,12)
    trace(3.5,18.5,8,18.5); trace(8,18.5,13,12)
    terminal(3.5,5.5,2); terminal(3.5,12,2); terminal(3.5,18.5,2)
    terminal(13,12,2.8,45); terminal(20.5,12,4.6,45)
    local sending = label(send,"…",UDim2.fromOffset(0,0),UDim2.fromOffset(32,32),"Accent","Medium",18)
    sending.TextXAlignment=Enum.TextXAlignment.Center; sending.Visible=false
    local function setSending(value)
        chat._sending=value; sendGlyph.Visible=not value; sending.Visible=value
    end
    hint = label(root, "", UDim2.new(0,24,1,-66), UDim2.new(1,-32,0,14), "SubText", "Regular", 10)
    connect(hint:GetPropertyChangedSignal("Text"),fitFooter)
    local hintVersion=0
    local function transientHint(text)
        hintVersion=hintVersion+1
        local version=hintVersion
        hint.Text=text
        task.delay(4,function() if not chat._destroyed and hintVersion==version and hint.Text==text then hint.Text="" end end)
    end
    chat._showHint=transientHint
    connect(hint:GetPropertyChangedSignal("Text"),function()
        typingLabel.Visible=hint.Text=="" and typingLabel.Text~="" and not chat._replyTarget
        replyLabel.Visible=hint.Text=="" and chat._replyTarget~=nil
        replyCancel.Visible=replyLabel.Visible
    end)
    local counter = label(composer, "", UDim2.new(1,-125,1,-13), UDim2.fromOffset(70,10), "SubText", "Regular", 9)
    counter.TextXAlignment = Enum.TextXAlignment.Right
    counter.Visible=false
    local docked
    mascotDock.OnDock=function(value)
        if docked==value or chat._destroyed then return end
        docked=value
        local reserve=value and ((Library.MascotSettings and Library.MascotSettings.Size and Library.MascotSettings.Size.X or 64)+8) or 0
        inputViewport.Size=UDim2.new(1,-95-reserve,0,28)
        typingLabel.Size=UDim2.new(1,-32-reserve,0,18)
        replyLabel.Size=UDim2.new(1,-62-reserve,0,18)
        counter.Position=UDim2.new(1,-125-reserve,1,-13)
    end
    local connectionLabel=label(composer,"Connecting...",UDim2.fromOffset(14,4),UDim2.new(1,-64,0,28),"SubText","Regular",12)
    connectionLabel.Name="ConnectionState"
    connectionLabel.TextTruncate=Enum.TextTruncate.AtEnd
    connectionLabel.Visible=false
    connectionLabel:SetAttribute("DendriteNoTranslate",true)
    local connectionVersion,lockTween=0,nil
    local function stopLockAnimation()
        if lockTween then lockTween:Cancel();lockTween=nil end
    end
    local unread = element("TextButton", {Visible = false, AutoButtonColor = false, Text = "New messages ↓", TextSize = 11, AnchorPoint = Vector2.new(0.5,1), Position = UDim2.new(0.5,0,1,-79), Size = UDim2.fromOffset(126,24)}, root, "Button")
    corner(unread, 12); stroke(unread); bind(unread, "TextColor3", "Accent"); bind(unread, "Font", "Medium", true)
    local function scrollBottom()
        history.CanvasPosition = Vector2.new(0, math.max(0, layout.AbsoluteContentSize.Y + historyBottomPadding - history.AbsoluteSize.Y))
        unread.Visible = false
    end
    requestScrollBottom=function()
        task.defer(function() if not chat._destroyed and scrollRequested then scrollRequested=false;scrollBottom() end end)
    end
    if scrollRequested then requestScrollBottom() end
    local function measure(row)
        if not row.Frame.Parent then return end
        local width = math.max(60, history.AbsoluteSize.X - 88)
        local bounds = TextService:GetTextSize(row.Body.Text, 13, Fonts.Regular, Vector2.new(width, 100000))
        local nameBounds = TextService:GetTextSize(row.Message.DisplayName,12,Fonts.Medium,Vector2.new(width,100000))
        local quoted=row.Quote and row.Quote.Visible and 40 or 0
        local timeWidth=TextService:GetTextSize(row.Clock.Text,10,Fonts.Regular,Vector2.new(200,20)).X
        local inline=bounds.Y<=18 and bounds.X+timeWidth+12<=width
        local bubbleWidth = math.min(width+24,math.max(132,bounds.X+24+(inline and timeWidth+12 or 0),nameBounds.X+46+(row.Message.Admin and 18 or 0)))
        local bodyHeight=bounds.Y+3
        local bubbleHeight=28+bodyHeight+(inline and 9 or 25)+quoted
        row.Frame.Size = UDim2.new(1,-4,0,bubbleHeight+2)
        row.Bubble.Size = UDim2.new(0,bubbleWidth,0,bubbleHeight)
        if row.Badge and row.Message.Admin then
            local nameWidth=math.max(1,math.min(nameBounds.X,bubbleWidth-64))
            row.Sender.Size=UDim2.fromOffset(nameWidth,17)
            row.Badge.Position=UDim2.fromOffset(16+nameWidth,9)
        else row.Sender.Size=UDim2.new(1,-46,0,17) end
        row.Bubble.Position = row.Own and UDim2.new(1,-bubbleWidth-44,0,1) or UDim2.fromOffset(44,1)
        row.Avatar.Position=row.Own and UDim2.new(1,-34,1,-38) or UDim2.new(0,2,1,-38)
        row.AvatarPlate.Position=row.Own and UDim2.new(1,-36,1,-40) or UDim2.new(0,0,1,-40)
        if row.Quote then
            row.Quote.Position=UDim2.fromOffset(10,28)
            row.Quote.Size=UDim2.fromOffset(bubbleWidth-20,34)
        end
        row.Body.Position=UDim2.fromOffset(12,28+quoted)
        row.Body.Size = UDim2.new(1,-24-(inline and timeWidth+12 or 0),0,bodyHeight)
        row.Clock.Size=UDim2.fromOffset(timeWidth+2,14)
        row.Clock.Position=UDim2.new(1,-timeWidth-12,1,-22)
    end
    function chat:ApplyBadgeUpdates(updates)
        if self._destroyed or type(updates)~="table" then return end
        local values={};for _,update in ipairs(updates) do if update.Id and type(update.Admin)=="boolean" then values[tostring(update.Id)]=update.Admin end end
        for _,row in ipairs(rows) do
            local enabled=values[row.Message.Id]
            if enabled~=nil and row.Own and self._badgeSyncing then enabled=self.AdminBadge and self.IsAdmin==true end
            if enabled~=nil and (row.Message.Admin~=enabled or enabled and not row.Badge or row.Badge and row.Badge.Visible~=enabled) then
                row.Message.Admin=enabled
                if enabled and not row.Badge then
                    row.Badge=element("ImageLabel",{Name="AdminBadge",BackgroundTransparency=1,Size=UDim2.fromOffset(14,14),ZIndex=5},row.Bubble)
                    Library:ApplyIcon(row.Badge,"shield-user");bind(row.Badge,"ImageColor3","Accent")
                end
                if row.Badge then row.Badge.Visible=enabled end
                measure(row)
            end
        end
    end
    local function messageTime(timestamp)
        local ok,parts=pcall(function() return DateTime.fromUnixTimestamp(timestamp):ToLocalTime() end)
        if not ok then
            local value=os.date("*t",timestamp)
            parts={Hour=value.hour,Minute=value.min}
        end
        local hour=parts.Hour%12
        return string.format("%d:%02d %s",hour==0 and 12 or hour,parts.Minute,parts.Hour>=12 and "PM" or "AM")
    end
    short = function(value, length)
        local text = tostring(value or ""):gsub("[%z\1-\8\11\12\14-\31]", "")
        if not utf8.len(text) then return nil end
        local offset = utf8.offset(text, length + 1)
        return offset and text:sub(1,offset-1) or text
    end
    local function safeMessage(text)
        if #text>4000 or not utf8.len(text) then return false end
        local marks,invisible,lines=0,0,0
        for _,code in utf8.codes(text) do
            if code<32 and code~=10 or code>=127 and code<=159 or code>=8234 and code<=8238 or code>=8294 and code<=8297 then return false end
            if code==10 then lines=lines+1;if lines>4 then return false end end
            if code>=768 and code<=879 or code>=6832 and code<=6911 or code>=7616 and code<=7679 or code>=8400 and code<=8447 or code>=65056 and code<=65071 then marks=marks+1 else marks=0 end
            if marks>8 then return false end
            if code>=8203 and code<=8207 or code==8288 or code==65279 then invisible=invisible+1;if invisible>16 then return false end end
        end
        return true
    end
    function chat:_ApplyTheme()
        for node, properties in pairs(bindings) do
            if node.Parent then
                for property, binding in pairs(properties) do
                    local role = binding[1]
                    node[property] = binding[2] and Fonts[role] or type(role) == "function" and role() or Theme[role]
                end
            else bindings[node] = nil end
        end
        for _, row in ipairs(rows) do measure(row) end
        if self._announcementOverlay then self._announcementOverlay:Relayout() end
        if self._pollOverlay then self._pollOverlay:Relayout() end
    end
    function chat:SetStatus(value,details)
        if self._destroyed then return end
        local allowed = {Preview=true, Connecting=true, Connected=true, Offline=true, Reconnecting=true}
        value = allowed[value] and value or "Offline"
        self._status = value
        if value~="Connected" and value~="Preview" then self:SetTypingUsers({}) end
        connectionVersion=connectionVersion+1
        local version=connectionVersion
        local ready=value=="Connected" or value=="Preview"
        input.TextEditable=ready;input.Active=ready
        input.TextTransparency=ready and 0 or 1
        input.PlaceholderText=ready and "Message..." or ""
        connectionLabel.Visible=not ready
        send.Active=ready;send.Selectable=ready
        counter.Visible=ready and (utf8.len(input.Text) or 0)>=math.ceil(maxLength*0.8)
        for _,part in ipairs(glyphParts) do part.BackgroundTransparency=ready and (input.Text:find("%S") and 0.12 or 0.5) or 0.82 end
        if ready then
            stopLockAnimation();composerStroke.Transparency=0.6;hint.Text=""
        else
            hovered=false
            pcall(function() input:ReleaseFocus() end)
            if not lockTween then
                lockTween=TweenService:Create(composerStroke,TweenInfo.new(0.85,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Transparency=0.85})
                lockTween:Play()
            end
            local remaining=details and tonumber(details.RetryIn)
            local reason=details and details.Reason or (value=="Connecting" and "Connecting to chat" or "Chat offline")
            local tick=0
            local function animate()
                if self._destroyed or connectionVersion~=version then return end
                tick=tick+1
                local suffix=string.rep(".",(tick-1)%3+1)
                if remaining and remaining>0 then
                    connectionLabel.Text=reason.." · Retry in "..math.ceil(remaining).."s"
                    remaining=remaining-1
                else connectionLabel.Text=value=="Connecting" and "Connecting to chat"..suffix or reason.." · Reconnecting"..suffix end
                task.delay(1,animate)
            end
            animate()
        end
    end
    function chat:GetStatus() return self._status end
    local function disposeRow(row)
        for _,connection in ipairs(row.Connections or {}) do connection:Disconnect() end
        if row.Menu then row.Menu:Destroy() end
        row.Frame:Destroy()
    end
    local function refreshBlocked(row)
        local hidden=not row.Own and blocked[senderKey(row.Message)]==true
        row.Body.Text=hidden and not row.Revealed and "Blocked user message · Tap to reveal" or row.Message.Text
        row.Sender.Text=hidden and "Blocked User" or row.Message.DisplayName
        if row.Quote then
            local reply=row.Message.ReplyTo
            row.Quote.Visible=not hidden or row.Revealed==true
            local blockedReply=reply and blocked[senderKey(reply)]
            row.QuoteName.Text=reply.Deleted and "Reply" or "Reply to "..(blockedReply and "Blocked User" or reply.DisplayName or "Hidden User")
            row.QuoteText.Text=(reply.Deleted and "Original message deleted" or blockedReply and "Blocked user message" or reply.Text or ""):gsub("\n"," ")
        end
        if row.Action then row.Action.Text=row.Own and "Delete message" or hidden and "Unblock user" or "Block user" end
        measure(row)
    end
    function chat:SetBlocked(message,enabled)
        scrollRequested=false
        local original=history.CanvasPosition.Y
        local atBottom=original+history.AbsoluteSize.Y>=layout.AbsoluteContentSize.Y+historyBottomPadding-48
        local anchor,anchorY
        if history.AbsolutePosition then
            for _,row in ipairs(rows) do
                if row.Frame.AbsolutePosition and row.Frame.AbsolutePosition.Y+row.Frame.AbsoluteSize.Y>history.AbsolutePosition.Y then anchor=row.Frame;anchorY=anchor.AbsolutePosition.Y;break end
            end
        end
        blocked[senderKey(message)]=enabled==true or nil
        for _,row in ipairs(rows) do row.Revealed=false;refreshBlocked(row) end
        self:SetTypingUsers(self._typingUsers or {})
        if self._replyTarget then self:SetReply(self._replyTarget) end
        task.delay(0.05,function()
            if self._destroyed then return end
            scrollRequested=false
            if atBottom then scrollBottom()
            elseif anchor and anchor.Parent then history.CanvasPosition=Vector2.new(0,math.max(0,history.CanvasPosition.Y+anchor.AbsolutePosition.Y-anchorY))
            else history.CanvasPosition=Vector2.new(0,original) end
        end)
    end
    function chat:RemoveMessage(id)
        id=tostring(id)
        if not deletedIds[id] then
            deletedIds[id]=true;deletedOrder[#deletedOrder+1]=id
            if #deletedOrder>500 then deletedIds[table.remove(deletedOrder,1)]=nil end
        end
        if self._replyTarget and self._replyTarget.Id==id then self:SetReply(nil) end
        for _,row in ipairs(rows) do
            if row.Message.ReplyTo and row.Message.ReplyTo.Id==id then row.Message.ReplyTo={Id=id,Deleted=true};refreshBlocked(row) end
        end
        for index,row in ipairs(rows) do
            if row.Message.Id==id then
                disposeRow(row);table.remove(rows,index);table.remove(self._messages,index);self._ids[id]=nil
                return true
            end
        end
        return false
    end
    function chat:JumpToMessage(id)
        if self._destroyed or not id then return false end
        for _,row in ipairs(rows) do
            if row.Message.Id==tostring(id) and row.Frame.Parent then
                if not row.Frame.AbsolutePosition or not history.AbsolutePosition then return false end
                scrollRequested=false
                local offset=history.CanvasPosition.Y+row.Frame.AbsolutePosition.Y-history.AbsolutePosition.Y-12
                local maximum=math.max(0,layout.AbsoluteContentSize.Y+historyBottomPadding-history.AbsoluteSize.Y)
                T(history,0.25,{CanvasPosition=Vector2.new(0,math.clamp(offset,0,maximum))}):Play()
                row._jumpVersion=(row._jumpVersion or 0)+1
                local version=row._jumpVersion
                T(row.Stroke,0.12,{Transparency=0.1}):Play()
                for _,edge in ipairs(row.TailGlow or {}) do T(edge,0.12,{BackgroundTransparency=0.1}):Play() end
                task.delay(0.9,function() if not self._destroyed and row.Frame.Parent and row._jumpVersion==version then T(row.Stroke,0.3,{Transparency=row.Own and 0.65 or 0.7}):Play();for _,edge in ipairs(row.TailGlow or {}) do T(edge,0.3,{BackgroundTransparency=1}):Play() end end end)
                return true
            end
        end
        return false
    end
    function chat:DeleteMessage(id)
        for _,row in ipairs(rows) do
            if row.Message.Id==tostring(id) and (row.Own or self.IsAdmin) then
                if not self._transport then return self:RemoveMessage(id) end
                if type(self._transport.Delete)~="function" then return false end
                task.spawn(function()
                    local ok,result=pcall(self._transport.Delete,self._transport,id)
                    if self._destroyed then return end
                    if ok and result then hint.Text="";self:RemoveMessage(id) else transientHint("Could not delete message · Try again") end
                end)
                return true
            end
        end
        return false
    end
    function chat:AddMessage(message,live)
        if self._destroyed or type(message) ~= "table" then return false end
        if message.Deleted and message.Id then return self:RemoveMessage(message.Id) end
        if type(message.Text) ~= "string" then return false end
        local text = short(message.Text, maxLength)
        if not text or not text:find("%S") or not safeMessage(text) then return false end
        local id = message.Id and short(message.Id, 128)
        if id and (self._ids[id] or deletedIds[id]) then return false end
        local userId = tonumber(message.UserId)
        if not userId or (userId < 1 and not (message.Hidden==true and userId==0)) or userId ~= math.floor(userId) or userId == math.huge then return false end
        local username = short(message.Username or "Unknown", 32) or "Unknown"
        local name = short(message.DisplayName or username, 48) or "Unknown"
        local timestamp = tonumber(message.Timestamp) or os.time()
        if timestamp ~= timestamp or timestamp < 0 or timestamp > 32503680000 then timestamp = os.time() end
        local normalized = {Id=id, Text=text, UserId=userId, Username=username, DisplayName=name, Timestamp=timestamp, Preview=message.Preview==true, Admin=message.Admin==true, Hidden=message.Hidden==true, SenderId=message.SenderId and short(message.SenderId,128) or nil}
        if type(message.ReplyTo)=="table" and message.ReplyTo.Id then
            local reply=message.ReplyTo
            normalized.ReplyTo={Id=short(reply.Id,128),Deleted=reply.Deleted==true,DisplayName=reply.Hidden and "Hidden User" or short(reply.DisplayName or "Hidden User",48),Text=short(reply.Text or "",120),SenderId=reply.SenderId and short(reply.SenderId,128) or nil,UserId=tonumber(reply.UserId),Hidden=reply.Hidden==true}
        end
        if normalized.Hidden then normalized.Username="Hidden User";normalized.DisplayName="Hidden User";name="Hidden User" end
        local atBottom = history.CanvasPosition.Y + history.AbsoluteSize.Y >= layout.AbsoluteContentSize.Y + historyBottomPadding - 48
        order = order + 1
        local isOwn = Players.LocalPlayer and userId == Players.LocalPlayer.UserId
        if normalized.SenderId and self._viewerId then isOwn=normalized.SenderId==self._viewerId end
        local frame = element("Frame", {Name = "ChatMessage", BackgroundTransparency = 1, LayoutOrder = order, Size = UDim2.new(1,-4,0,72)}, history)
        local bubble = element("Frame", {Name = "MessageBubble", BackgroundTransparency = isOwn and 0.04 or 0.12, Size = UDim2.new(1,-52,1,-2), Position = UDim2.fromOffset(44,1)}, frame,
            isOwn and function() return Theme.Panel:Lerp(Theme.Accent, 0.075) end or function() return Theme.Panel:Lerp(Theme.Accent,0.035) end)
        corner(bubble,9)
        local tail=element("Frame",{Name="MessageBubbleTail",BackgroundTransparency=1,Size=UDim2.fromOffset(14,10),
            Position=isOwn and UDim2.new(1,-5,1,-10) or UDim2.new(0,-9,1,-10)},bubble)
        local tailGlow={}
        local tailWidths={5,5,6,6,7,8,9,11,13,14}
        for y,width in ipairs(tailWidths) do
            element("Frame",{BorderSizePixel=0,BackgroundTransparency=isOwn and 0.04 or 0.12,
                Position=UDim2.fromOffset(isOwn and 0 or 14-width,y-1),Size=UDim2.fromOffset(width,1)},tail,
                isOwn and function() return Theme.Panel:Lerp(Theme.Accent,0.075) end or function() return Theme.Panel:Lerp(Theme.Accent,0.035) end)
        end
        for y,width in ipairs(tailWidths) do
            local previous=tailWidths[math.max(1,y-1)]
            local edge=element("Frame",{Name="BubbleTailHighlight",BorderSizePixel=0,BackgroundTransparency=1,
                Position=UDim2.fromOffset(isOwn and previous-1 or 14-width,y-1),Size=UDim2.fromOffset(math.max(1,width-previous+1),1)},tail,
                isOwn and "Stroke" or function() return Theme.Stroke:Lerp(Theme.Accent,0.12) end)
            tailGlow[#tailGlow+1]=edge
        end
        tailGlow[#tailGlow+1]=element("Frame",{Name="BubbleTailHighlight",BorderSizePixel=0,BackgroundTransparency=1,Position=UDim2.fromOffset(0,9),Size=UDim2.fromOffset(14,1)},tail,
            isOwn and "Stroke" or function() return Theme.Stroke:Lerp(Theme.Accent,0.12) end)
        local bubbleStroke=stroke(bubble); bubbleStroke.Transparency=isOwn and 0.65 or 0.7
        if not isOwn then
            bind(bubbleStroke,"Color",function() return Theme.Stroke:Lerp(Theme.Accent,0.12) end)
        end
        local avatarPlate=element("Frame",{Name="MessageAvatarPlate",BorderSizePixel=0,BackgroundTransparency=0.12,
            Position=isOwn and UDim2.new(1,-36,0,6) or UDim2.fromOffset(0,6),Size=UDim2.fromOffset(34,34)},frame,"Panel")
        corner(avatarPlate,17)
        local avatarStroke=stroke(avatarPlate);avatarStroke.Transparency=0.66
        bind(avatarStroke,"Color",function() return Theme.Stroke:Lerp(Theme.Accent,0.3) end)
        local avatar = element("ImageLabel", {BackgroundTransparency = 1, Position = isOwn and UDim2.new(1,-34,0,8) or UDim2.fromOffset(2,8), Size = UDim2.fromOffset(30,30),
            Image = normalized.Hidden and "rbxassetid://124074168388309" or "rbxthumb://type=AvatarHeadShot&id=" .. userId .. "&w=150&h=150", ScaleType = Enum.ScaleType.Fit}, frame)
        corner(avatar, 16)
        local sender = label(bubble, name, UDim2.fromOffset(12,8), UDim2.new(1,-24,0,17), "Accent", "Medium", 12)
        local badge
        if normalized.Admin then
            badge=element("ImageLabel",{Name="AdminBadge",BackgroundTransparency=1,Position=UDim2.fromOffset(12,9),Size=UDim2.fromOffset(14,14),ZIndex=5},bubble)
            Library:ApplyIcon(badge,"shield-user");bind(badge,"ImageColor3","Accent")
        end
        sender.TextTruncate = Enum.TextTruncate.AtEnd
        sender:SetAttribute("DendriteNoTranslate", true)
        local clock = label(bubble, messageTime(timestamp), UDim2.new(1,-80,1,-22), UDim2.fromOffset(68,14), "SubText", "Regular", 10)
        clock.Name="MessageTime"
        clock.TextXAlignment = Enum.TextXAlignment.Right
        clock:SetAttribute("DendriteNoTranslate", true)
        local body = label(bubble, text, UDim2.fromOffset(12,28), UDim2.new(1,-24,0,24), "Text", "Regular", 13)
        body.TextWrapped = true; body.TextYAlignment = Enum.TextYAlignment.Top
        body:SetAttribute("DendriteNoTranslate", true)
        local row = {Frame=frame, Bubble=bubble, Body=body, Sender=sender, Badge=badge, Message=normalized, Own=isOwn,Avatar=avatar,AvatarPlate=avatarPlate,Clock=clock,Stroke=bubbleStroke,TailGlow=tailGlow,Connections={}}
        if normalized.ReplyTo then
            row.Quote=element("Frame",{Name="ReplyQuote",ZIndex=5,Active=true,BackgroundTransparency=0.25,Size=UDim2.fromOffset(146,34),ClipsDescendants=true},bubble,function() return Theme.Panel:Lerp(Theme.Accent,0.065) end)
            corner(row.Quote,7)
            local quoteRail=element("Frame",{Name="ReplyReferenceAccent",BorderSizePixel=0,BackgroundTransparency=0.25,Position=UDim2.fromOffset(0,0),Size=UDim2.new(0,3,1,0)},row.Quote,"Accent")
            row.QuoteName=label(row.Quote,"",UDim2.fromOffset(12,0),UDim2.new(1,-16,0,15),"Accent","Medium",11)
            row.QuoteName.TextTruncate=Enum.TextTruncate.AtEnd
            row.QuoteName:SetAttribute("DendriteNoTranslate",true)
            row.QuoteText=label(row.Quote,"",UDim2.fromOffset(12,16),UDim2.new(1,-16,0,14),"SubText","Regular",10)
            row.QuoteText.TextTruncate=Enum.TextTruncate.AtEnd
            row.QuoteText:SetAttribute("DendriteNoTranslate",true)
        end
        local function rowConnect(signal,callback) row.Connections[#row.Connections+1]=signal:Connect(callback) end
        local touch=element("TextButton",{Name="MessageTouchTarget",BackgroundTransparency=1,Text="",AutoButtonColor=false,Size=UDim2.new(1,0,1,0),ZIndex=4},bubble)
        if row.Quote then
            local quoteButton=element("TextButton",{Name="JumpToReply",Active=true,BackgroundTransparency=1,Text="",AutoButtonColor=false,Size=UDim2.new(1,0,1,0),ZIndex=7},row.Quote)
            rowConnect(quoteButton.MouseButton1Click,function()
                local reply=row.Message.ReplyTo
                if reply and not reply.Deleted then chat:JumpToMessage(reply.Id) end
            end)
        end
        local nameHit=element("TextButton",{Name="SenderProfileHover",BackgroundTransparency=1,Text="",AutoButtonColor=false,Position=UDim2.fromOffset(12,8),Size=UDim2.new(1,-46,0,17),ZIndex=5},bubble)
        local nameUnderline=element("Frame",{Name="SenderHoverUnderline",BorderSizePixel=0,AnchorPoint=Vector2.new(0.5,1),Position=UDim2.new(0.5,0,1,1),Size=UDim2.fromOffset(0,1),ZIndex=6},nameHit,"Accent")
        local nameHovered,avatarHovered=false,false
        local function profileHover(active,avatarHover)
            if avatarHover then avatarHovered=active else nameHovered=active end
            local width=math.min(math.max(0,sender.AbsoluteSize.X),TextService:GetTextSize(sender.Text,12,Fonts.Medium,Vector2.new(1000,30)).X)
            nameUnderline.Position=UDim2.fromOffset(width/2,18)
            T(nameUnderline,0.2,{Size=UDim2.fromOffset((nameHovered or avatarHovered) and width or 0,1)}):Play()
        end
        local function profileAllowed()
            if settingsMenu.Visible or profilePanel.Visible then return false end
            for _,other in ipairs(rows) do if other.Menu and other.Menu.Visible then return false end end
            return true
        end
        rowConnect(nameHit.MouseButton1Click,function() if profileAllowed() then chat:OpenProfile(id) end end)
        local avatarHit=element("TextButton",{Name="AvatarProfile",Text="",BackgroundTransparency=1,Size=UDim2.new(1,0,1,0),ZIndex=5},avatar)
        rowConnect(avatarHit.MouseButton1Click,function() if profileAllowed() then chat:OpenProfile(id) end end)
        rowConnect(avatarHit.MouseEnter,function() if profileAllowed() then profileHover(true,true) end end)
        rowConnect(avatarHit.MouseLeave,function() profileHover(false,true) end)
        rowConnect(nameHit.MouseEnter,function() if profileAllowed() then profileHover(true,false) end end)
        rowConnect(nameHit.MouseLeave,function() profileHover(false,false) end)
        rowConnect(avatar.MouseEnter,function() if profileAllowed() then profileHover(true,true) end end)
        rowConnect(avatar.MouseLeave,function() profileHover(false,true) end)
        local more=element("TextButton",{Name="MessageOptions",Text="···",TextSize=16,AutoButtonColor=false,BackgroundTransparency=0.15,
            Visible=false,Position=UDim2.new(1,-29,0,3),Size=UDim2.fromOffset(24,22),ZIndex=6},bubble,"Panel")
        corner(more,5);bind(more,"TextColor3","SubText");bind(more,"Font","Medium",true)
        local menu=element("Frame",{Name="MessageMenu",Active=true,Visible=false,Size=UDim2.fromOffset(168,98),ZIndex=40},root,"Panel")
        corner(menu,9);local menuStroke=stroke(menu);menuStroke.Transparency=0.5
        local menuHeading=label(menu,"Message",UDim2.fromOffset(12,5),UDim2.new(1,-24,0,17),"SubText","Medium",10)
        menuHeading.ZIndex=41
        local menuRule=element("Frame",{BorderSizePixel=0,BackgroundTransparency=0.65,Position=UDim2.fromOffset(10,24),Size=UDim2.new(1,-20,0,1),ZIndex=41},menu,"Stroke")
        local action=element("TextButton",{Name="MessageAction",Text=isOwn and "Delete message" or "Block user",TextSize=12,AutoButtonColor=false,
            BackgroundTransparency=0.45,Position=UDim2.fromOffset(6,62),Size=UDim2.new(1,-12,0,30),ZIndex=41},menu,"Button")
        corner(action,6);bind(action,"TextColor3","Text");bind(action,"Font","Medium",true)
        row.Menu=menu;row.More=more
        local function menuIcon(button,kind)
            button.TextXAlignment=Enum.TextXAlignment.Left
            Create("UIPadding",{PaddingLeft=UDim.new(0,32),PaddingRight=UDim.new(0,5),Parent=button})
            local icon=element("ImageLabel",{Name=kind.."Icon",BackgroundTransparency=1,Position=UDim2.fromOffset(-24,5),Size=UDim2.fromOffset(20,20),ZIndex=42,ScaleType=Enum.ScaleType.Fit},button)
            Library:ApplyIcon(icon,kind=="Trash" and "trash-2" or kind=="Reply" and "reply" or "ban")
            bind(icon,"ImageColor3","SubText")
            local hoverLine=element("Frame",{BorderSizePixel=0,BackgroundTransparency=0.25,AnchorPoint=Vector2.new(0,0.5),Position=UDim2.new(0,-29,0.5,0),Size=UDim2.fromOffset(2,0),ZIndex=42},button,"Accent")
            corner(hoverLine,1)
            rowConnect(button.MouseEnter,function()
                bind(button,"BackgroundColor3","Hover")
                bind(icon,"ImageColor3","Accent")
                T(button,0.12,{BackgroundTransparency=0.08}):Play()
                T(hoverLine,0.15,{Size=UDim2.fromOffset(2,12)}):Play()
            end)
            rowConnect(button.MouseLeave,function()
                bind(button,"BackgroundColor3","Button")
                bind(icon,"ImageColor3","SubText")
                T(button,0.12,{BackgroundTransparency=0.45}):Play()
                T(hoverLine,0.15,{Size=UDim2.fromOffset(2,0)}):Play()
            end)
        end
        menuIcon(action,isOwn and "Trash" or "Block")
        row.Action=action
        sender.Size=UDim2.new(1,normalized.Admin and -64 or -46,0,17)
        local function menuOpen()
            if settingsMenu.Visible or profilePanel.Visible then return true end
            for _,other in ipairs(rows) do if other.Menu and other.Menu.Visible then return true end end
            return false
        end
        rowConnect(bubble.MouseEnter,function() if not menuOpen() then more.Visible=true end end)
        rowConnect(bubble.MouseLeave,function() if not menu.Visible then more.Visible=false end end)
        rowConnect(touch.MouseButton1Click,function()
            if menuOpen() then return end
            more.Visible=true
            if not row.Own and blocked[senderKey(normalized)] then row.Revealed=not row.Revealed;refreshBlocked(row) end
        end)
        rowConnect(more.MouseButton1Click,function()
            if settingsMenu.Visible then return end
            local opening=not menu.Visible
            if chat.IsAdmin and not isOwn and not row.AdminDelete then
                local remove=element("TextButton",{Name="AdminDelete",Text="Delete message",TextSize=12,AutoButtonColor=false,BackgroundTransparency=0.45,Position=UDim2.fromOffset(6,96),Size=UDim2.new(1,-12,0,30),ZIndex=41},menu,"Button")
                corner(remove,5);bind(remove,"TextColor3","Text");bind(remove,"Font","Medium",true);menuIcon(remove,"Trash")
                row.AdminDelete=remove;rowConnect(remove.MouseButton1Click,function() menu.Visible=false;chat:DeleteMessage(id) end)
            end
            if row.AdminDelete then row.AdminDelete.Visible=chat.IsAdmin==true;menu.Size=UDim2.fromOffset(168,chat.IsAdmin and 132 or 98) end
            for _,other in ipairs(rows) do if other.Menu then other.Menu.Visible=false end end
            settingsMenu.Visible=false
            if opening then
                local origin=root.AbsolutePosition
                local position=more.AbsolutePosition
                if origin and position then
                    local x=position.X-origin.X+more.AbsoluteSize.X+6
                    local y=position.Y-origin.Y
                    if x+168>root.AbsoluteSize.X-4 then x=position.X-origin.X-174 end
                    menu.Position=UDim2.fromOffset(math.max(4,x),math.clamp(y,4,math.max(4,root.AbsoluteSize.Y-menu.AbsoluteSize.Y-4)))
                end
            end
            menu.Visible=opening
        end)
        rowConnect(action.MouseButton1Click,function()
            menu.Visible=false;more.Visible=false
            if isOwn then chat:DeleteMessage(id) else chat:SetBlocked(normalized,not blocked[senderKey(normalized)]) end
        end)
        local replyButton=element("TextButton",{Name="ReplyMessage",Text="Reply",TextSize=12,AutoButtonColor=false,BackgroundTransparency=0.45,Position=UDim2.fromOffset(6,28),Size=UDim2.new(1,-12,0,30),ZIndex=41},menu,"Button")
        corner(replyButton,5);bind(replyButton,"TextColor3","Text");bind(replyButton,"Font","Medium",true)
        menuIcon(replyButton,"Reply")
        rowConnect(replyButton.MouseButton1Click,function() menu.Visible=false;more.Visible=false;chat:SetReply(normalized);pcall(function() input:CaptureFocus() end) end)
        rows[#rows+1] = row; self._messages[#self._messages+1] = normalized
        if id then self._ids[id] = true end
        refreshBlocked(row)
        if #rows > limit then
            local old = table.remove(rows,1); local removed = table.remove(self._messages,1)
            if removed.Id then self._ids[removed.Id] = nil end
            disposeRow(old)
        end
        body.TextTransparency = 1; T(body,0.16,{TextTransparency=0}):Play()
        local alreadyNotified=id and notificationIds[id]
        if id and not alreadyNotified then
            notificationIds[id]=true;notificationOrder[#notificationOrder+1]=id
            if #notificationOrder>512 then notificationIds[table.remove(notificationOrder,1)]=nil end
        end
        local reply=normalized.ReplyTo
        local toMe=reply and not reply.Deleted and (reply.SenderId and self._viewerId and reply.SenderId==self._viewerId or not (reply.SenderId and self._viewerId) and reply.UserId==Players.LocalPlayer.UserId)
        if live==true and id and not alreadyNotified and not isOwn and toMe and not blocked[senderKey(normalized)] and self.NotifySoundEnabled and not self:IsVisible() then
            pcall(function()
                local service=SRV("SoundService")
                if not self._notifySound then self._notifySound=Create("Sound",{Name="DendriteReplyNotify",SoundId="rbxassetid://91271439961236",Volume=1,Looped=false,Parent=service}) end
                service:PlayLocalSound(self._notifySound)
            end)
        end
        if atBottom or isOwn then scrollRequested = true else unread.Visible = true end
        task.defer(function() if not self._destroyed and scrollRequested then scrollBottom() end end)
        return true
    end
    function chat:GetMessages()
        local copy = {}
        for i, message in ipairs(self._messages) do
            copy[i] = table.clone(message)
            if message.ReplyTo then copy[i].ReplyTo=table.clone(message.ReplyTo) end
        end
        return copy
    end
    function chat:Clear()
        for _, row in ipairs(rows) do disposeRow(row) end
        rows = {}; self._messages = {}; self._ids = {}; unread.Visible = false
    end
    local function closeTransport(connection)
        if type(connection) == "function" then pcall(connection)
        elseif connection then pcall(function() connection:Disconnect() end) end
    end
    function chat:SetTransport(adapter)
        if self._destroyed then return false end
        if adapter ~= nil and (type(adapter) ~= "table" or type(adapter.Send) ~= "function") then return false end
        self._generation = self._generation + 1
        self._pendingSend = nil
        setSending(false)
        closeTransport(self._subscription); self._subscription = nil
        self._transport = adapter
        if not adapter then self:SetStatus("Preview"); return true end
        self:Clear(); self:SetStatus("Connecting")
        local generation = self._generation
        task.spawn(function()
            local ok, subscription = pcall(function()
                if adapter.Connect then
                    return adapter:Connect(function(message,live)
                        if not self._destroyed and self._generation == generation then self:AddMessage(message,live) end
                    end, function(state,profile,details)
                        if not self._destroyed and self._generation == generation then
                            if type(profile)=="table" and type(profile.SenderId)=="string" then self._viewerId=profile.SenderId end
                            self:SetStatus(state,details)
                        end
                    end)
                end
            end)
            if self._destroyed or self._generation ~= generation then closeTransport(subscription); return end
            if not ok then self:SetStatus("Offline"); hint.Text = "Connection failed · Try reconnecting"; return end
            self._subscription = subscription
            if self._status == "Connecting" and not adapter.ManagesStatus then self:SetStatus("Connected") end
        end)
        return true
    end
    if UserInputService and UserInputService.InputBegan then
        local function contains(node,point)
            if not node or not node.Visible or not node.AbsolutePosition then return false end
            local p,size=node.AbsolutePosition,node.AbsoluteSize
            return point.X>=p.X and point.Y>=p.Y and point.X<=p.X+size.X and point.Y<=p.Y+size.Y
        end
        connect(UserInputService.InputBegan,function(inputObject)
            local kind=inputObject.UserInputType
            if kind~=Enum.UserInputType.MouseButton1 and kind~=Enum.UserInputType.Touch then return end
            local point=inputObject.Position
            if not point then return end
            if profilePanel.Visible and not contains(profilePanel,point) then profilePanel.Visible=false;chat._profileRequest=(chat._profileRequest or 0)+1 end
            if not contains(settingsButton,point) and not contains(settingsMenu,point) then settingsMenu.Visible=false end
            for _,row in ipairs(rows) do
                if row.Menu and not contains(row.More,point) and not contains(row.Menu,point) then row.Menu.Visible=false;row.More.Visible=false end
            end
        end)
        connect(history:GetPropertyChangedSignal("CanvasPosition"),function()
            for _,row in ipairs(rows) do if row.Menu then row.Menu.Visible=false end end
        end)
    end
    local spamCount=math.clamp(math.floor(tonumber(options.SpamCount) or 7),2,100)
    local repeatText,repeatCount,spamUntil,spamLastAt=nil,0,0,-math.huge
    local function recordSent(text)
        if spamUntil>0 and os.clock()>=spamUntil then repeatCount=0;spamUntil=0 end
        local fingerprint=text:lower():gsub("%s+"," ")
        repeatCount=repeatText==fingerprint and repeatCount+1 or 1
        repeatText=fingerprint;spamLastAt=os.clock()
        if repeatCount>=spamCount and spamUntil==0 then spamUntil=os.clock()+30 end
    end
    local slowmodeNotice = 0
    local function showSlowmode(seconds,spam)
        slowmodeNotice=slowmodeNotice+1
        local notice=slowmodeNotice
        local deadline=os.clock()+math.max(0.1,seconds)
        local previous
        local function update()
            if chat._destroyed or notice~=slowmodeNotice then return end
            if chat._status~="Connected" and chat._status~="Preview" then return end
            local remaining=deadline-os.clock()
            if remaining<=0 then
                if hint.Text==previous then hint.Text="" end
                return
            end
            previous=(spam and "Spam detected · Wait " or "Slowmode · Wait ")..string.format("%.1f",remaining).."s"
            hint.Text=previous
            task.delay(0.1,update)
        end
        update()
    end
    function chat:Send(text)
        if self._destroyed or self._sending then return false end
        text = short(text or input.Text, maxLength)
        if not text then return false end
        text = text:match("^%s*(.-)%s*$")
        if text == "" then return false end
        if not safeMessage(text) then transientHint("Message contains unsupported text");return false end
        if self._status ~= "Preview" and self._status ~= "Connected" then hint.Text="Chat is offline · Draft kept"; return false end
        if os.clock()<spamUntil and os.clock()-spamLastAt<slowmode+5 then showSlowmode(slowmode+5-(os.clock()-spamLastAt),true);return false end
        if os.clock() - lastSend < slowmode then showSlowmode(slowmode-(os.clock()-lastSend)); return false end
        slowmodeNotice=slowmodeNotice+1
        lastSend = os.clock()
        local replyTarget=self._replyTarget
        if not self._transport then
            local player = Players.LocalPlayer
            self:AddMessage({Text=text, UserId=player and player.UserId or 1, Username=player and player.Name or "You", DisplayName=player and player.DisplayName or "You", Hidden=self.HiddenMode, ReplyTo=replyTarget, Preview=true})
            recordSent(text)
            self:SetReply(nil)
            input.Text=""; hint.Text=""
            return true
        end
        setSending(true)
        local generation = self._generation
        local clientId = HttpService:GenerateGUID(false)
        self._pendingSend = clientId
        task.delay(math.clamp(tonumber(options.SendTimeout) or 15, 3, 60),function()
            if self._destroyed or self._generation ~= generation or self._pendingSend ~= clientId then return end
            self._pendingSend=nil; setSending(false)
            hint.Text="Message timed out · Draft kept"
        end)
        task.spawn(function()
            local ok, result, err, retryAfter = pcall(self._transport.Send, self._transport, text, clientId, self.HiddenMode, replyTarget and replyTarget.Id)
            if self._destroyed or self._generation ~= generation or self._pendingSend ~= clientId then return end
            self._pendingSend=nil
            setSending(false)
            if not ok or result == false or err then
                if err=="hidden_mode_disabled" then
                    self._serverHiddenMode=false;self:SetHiddenMode(false);transientHint("Hidden Mode is currently disabled")
                elseif err=="timed_out" then
                    self._timeoutUntil=os.clock()+(retryAfter or 1)
                    transientHint("You are timed out - "..tostring(retryAfter or 1).."s remaining")
                elseif err=="spam_detected" then
                    spamUntil=os.clock()+30;spamLastAt=os.clock()
                    showSlowmode(retryAfter or slowmode+5,true)
                elseif err=="rate_limited" or err=="slowmode" then showSlowmode(math.max(1,retryAfter or slowmode))
                else hint.Text="Message not sent · Draft kept" end
                return
            end
            if type(result) ~= "table" or not self:AddMessage(result) and not (result.Id and self._ids[tostring(result.Id)]) then
                hint.Text="Message not confirmed · Draft kept"; return
            end
            recordSent(text)
            if self._replyTarget==replyTarget then self:SetReply(nil) end
            if input.Text:match("^%s*(.-)%s*$") == text then input.Text="" end
            hint.Text=""
        end)
        return true
    end
    function chat:Select() category:Select(); page:Select() end
    function chat:Destroy()
        if self._destroyed then return end
        self._destroyed=true; self._generation=self._generation+1
        if self._announcementOverlay then self._announcementOverlay:Destroy();self._announcementOverlay=nil end
        if self._pollOverlay then self._pollOverlay:Destroy();self._pollOverlay=nil end
        if self._notifySound then self._notifySound:Destroy();self._notifySound=nil end
        connectionVersion=connectionVersion+1;stopLockAnimation()
        closeTransport(self._subscription)
        for _, connection in ipairs(self._connections) do connection:Disconnect() end
        for _,row in ipairs(rows) do disposeRow(row) end
        self._connections={}; self._messages={}; self._ids={}; rows={}
        local index = table.find(owner._globalChats or {},self)
        if index then table.remove(owner._globalChats,index) end
        index=table.find(category._pages or {},page)
        if index then table.remove(category._pages,index) end
        page._frame:Destroy(); page._tabButton:Destroy()
        if category._selectedPage == page then category._selectedPage=nil; if not owner._unloading and category._pages[1] then category._pages[1]:Select() end end
    end
    connect(layout:GetPropertyChangedSignal("AbsoluteContentSize"),function()
        history.CanvasSize=UDim2.fromOffset(0,layout.AbsoluteContentSize.Y+historyBottomPadding)
        if scrollRequested then scrollRequested=false; scrollBottom() end
    end)
    connect(history:GetPropertyChangedSignal("AbsoluteSize"),function()
        for _, row in ipairs(rows) do measure(row) end
        if scrollRequested then task.defer(function() if not chat._destroyed and scrollRequested then scrollRequested=false;scrollBottom() end end) end
    end)
    connect(input:GetPropertyChangedSignal("Text"),function()
        local clean = short(input.Text,maxLength) or ""
        if input.Text ~= clean then input.Text=clean end
        if chat._transport and type(chat._transport.SetTyping)=="function" and chat._status=="Connected" then
            chat._transport:SetTyping(clean:find("%S")~=nil,chat.HiddenMode)
        end
        counter.Text=tostring(utf8.len(clean) or 0).." / "..maxLength
        local ready=chat._status=="Connected" or chat._status=="Preview"
        counter.Visible=ready and (utf8.len(clean) or 0)>=math.ceil(maxLength*0.8)
        local opacity=ready and (clean:find("%S") and 0.12 or 0.5) or 0.82
        for _, part in ipairs(glyphParts) do T(part,0.12,{BackgroundTransparency=opacity}):Play() end
    end)
    connect(input.Focused,function()
        if chat._status~="Connected" and chat._status~="Preview" then return end
        bind(composerStroke,"Color","Accent")
        T(composerStroke,0.16,{Transparency=0.25}):Play()
    end)
    connect(input.FocusLost,function(enterPressed)
        bind(composerStroke,"Color","Stroke")
        if chat._status=="Connected" or chat._status=="Preview" then T(composerStroke,0.16,{Transparency=0.6}):Play() end
        if chat._transport and type(chat._transport.SetTyping)=="function" then chat._transport:SetTyping(false,chat.HiddenMode) end
        if enterPressed then chat:Send() end
    end)
    connect(send.MouseButton1Click,function()
        if not chat:Send() then return end
        T(glyphScale,0.08,{Scale=0.88}):Play()
        task.delay(0.08,function()
            if chat._destroyed then return end
            T(glyphScale,0.16,{Scale=hovered and 1.06 or 1}):Play()
        end)
    end)
    connect(send.MouseEnter,function()
        if chat._status~="Connected" and chat._status~="Preview" then return end
        hovered=true
        T(send,0.12,{BackgroundTransparency=0.92}):Play()
        bind(sendStroke,"Color","Accent")
        T(sendStroke,0.14,{Transparency=0.45}):Play()
        T(glyphScale,0.16,{Scale=1.06}):Play()
        for _, part in ipairs(glyphParts) do T(part,0.12,{BackgroundTransparency=0}):Play() end
    end)
    connect(send.MouseLeave,function()
        hovered=false
        T(send,0.12,{BackgroundTransparency=1}):Play()
        bind(sendStroke,"Color","Stroke")
        T(sendStroke,0.14,{Transparency=0.8}):Play()
        T(glyphScale,0.16,{Scale=1}):Play()
        local ready=chat._status=="Connected" or chat._status=="Preview"
        for _, part in ipairs(glyphParts) do T(part,0.12,{BackgroundTransparency=ready and (input.Text:find("%S") and 0.12 or 0.5) or 0.82}):Play() end
    end)
    connect(unread.MouseButton1Click,scrollBottom)
    self._globalChats=self._globalChats or {}; self._globalChats[#self._globalChats+1]=chat
    if options.Preview ~= false and not options.Transport and not options.Endpoint then
        chat:AddMessage({Id="preview-1",UserId=1,Username="builderman",DisplayName="Alex",Text="Anyone around? Just joined.",Timestamp=os.time()-180,Preview=true})
        chat:AddMessage({Id="preview-2",UserId=156,Username="Shedletsky",DisplayName="Sam",Text="Yeah, welcome in. What are you playing?",Timestamp=os.time()-120,Preview=true})
    end
    if owner._chatConfigState then chat:ApplyConfig(owner._chatConfigState) end
    if options.Transport then chat:SetTransport(options.Transport)
    elseif options.Endpoint then
        chat:SetTransport(self:CreateChatTransport({Endpoint=options.Endpoint,AccessKey=options.AccessKey,GetAccessKey=options.GetAccessKey,Request=options.Request,AllowLocalhost=options.AllowLocalhost,InitialHistoryLimit=options.InitialHistoryLimit,
            OnActiveUsers=function(value,online) if not chat._destroyed and window._activeUsersFooter then window._activeUsersFooter:Set(value,online) end end,
            OnAnnouncement=function(packet) if not chat._destroyed then chat:ShowAnnouncement(packet) end end,
            OnPoll=function(packet) if not chat._destroyed then chat:ShowPoll(packet) end end,
            OnTimeout=function(seconds) if not chat._destroyed then chat._timeoutUntil=seconds>0 and os.clock()+seconds or nil end end,
            OnBadgeUpdates=function(updates) if not chat._destroyed then chat:ApplyBadgeUpdates(updates) end end,
            OnBadgeState=function(enabled) if not chat._destroyed and not chat._badgeSyncing and chat._configBadgeWanted==nil then chat:SetAdminBadge(enabled,false) end end,
            OnAdmin=function(enabled) if not chat._destroyed then chat:SetAdmin(enabled) end end,
            OnSettings=function(value) if not chat._destroyed then chat:SetServerSettings(value) end end,
            OnTyping=function(users) if not chat._destroyed then chat:SetTypingUsers(users) end end,
            PollWhenHidden=function() return not chat._destroyed and chat.NotifySoundEnabled end,
            IsVisible=function() return chat:IsVisible() end}))
    else chat:SetStatus("Preview") end
    return chat
end

function Library:AddGlobalChat(category, options)
    assert(self._activeWindow,"Create a window before adding global chat")
    return self._activeWindow:AddGlobalChat(category,options)
end

function Library:AddConfigSystem(group, opts)
    if self and self._activeWindow and self._activeWindow.AddConfigSystem then
        return self._activeWindow:AddConfigSystem(group, opts)
    end
    return nil
end

function Library:AddThemes(group, opts)
    if self and self._activeWindow and self._activeWindow.AddThemes then
        return self._activeWindow:AddThemes(group, opts)
    end
    return nil
end

return Library
