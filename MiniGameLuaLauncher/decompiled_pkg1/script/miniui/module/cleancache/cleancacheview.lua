local CleanCacheView = Class("CleanCacheView", ClassList.MiniUICommonNodeClass)

local function _DebugLog(...)
  if GetClientInfo():isPC() then
    print("CleanCacheView", ...)
  elseif GetClientInfo():isAndroid() then
    g_ASLog("CleanCacheView", ...)
  else
    print("CleanCacheView", ...)
  end
end

local function _isNotEmptyStr(str)
  return str and str ~= ""
end

local _spaceStr = (function()
  local GBYTE = 1073741824
  local MBYTE = 1048576
  local KBYTE = 1024
  return function(num)
    local digit, unit = 0, ""
    if num >= GBYTE then
      digit, unit = num / GBYTE, " GB"
    elseif num >= MBYTE then
      digit, unit = num / MBYTE, " MB"
    elseif num >= KBYTE then
      digit, unit = num / KBYTE, " KB"
    elseif 0 <= num then
      digit, unit = num, " B"
    end
    local strDigit = string.gsub(string.format("%.2f", digit), "%.0*$", "")
    return strDigit .. unit
  end
end)()
local _CTRL_STATUS = {NORMAL = 0, LOOKUP = 1}

local function uiTextText(text)
  if text then
    local s = text:getText()
    local stringId = string.match(s, "%$(%d+)")
    if stringId then
      local tbStr = GetS(tonumber(stringId))
      text:setText(tbStr or "")
    end
  end
end

local function preProcessItem(item)
  local text_title = tolua.cast(item:getChild("text_title"), "miniui.GTextField")
  uiTextText(text_title)
  local text_desc = tolua.cast(item:getChild("text_desc"), "miniui.GTextField")
  uiTextText(text_desc)
  local img_title = item:getChild("img_title")
  local top = img_title:getY()
  local img_line = item:getChild("img_line")
  local bottom_top = img_line:getY()
  local bottom_height = img_line:getHeight()
  local height = bottom_top + bottom_height - top
  item:setHeight(height)
  local btn_cleanup = item:getChild("btn_cleanup")
  btn_cleanup:setY(height / 2 - 5)
end

function CleanCacheView:onLoad()
  _DebugLog("CleanCacheView:onLoad", self.rootNode)
  if not self.rootNode then
    return
  end
  local list = tolua.cast(self.rootNode:getChild("list"), "miniui.GList")
  local item_total = tolua.cast(list:getChild("item_total"), "miniui.GComponent")
  preProcessItem(item_total)
  local item_cache = tolua.cast(list:getChild("item_cache"), "miniui.GComponent")
  preProcessItem(item_cache)
  local item_skinavatar = tolua.cast(list:getChild("item_skinavatar"), "miniui.GComponent")
  preProcessItem(item_skinavatar)
  local item_map = tolua.cast(list:getChild("item_map"), "miniui.GComponent")
  preProcessItem(item_map)
  self._controller = self.rootNode:getController("c1")
  self.widgets = {
    bkg_mask = self.rootNode:getChild("background_mask"),
    btn_cleanCache = tolua.cast(item_cache:getChild("btn_cleanup"), "miniui.GButton"),
    btn_cleanSkinAvatar = tolua.cast(item_skinavatar:getChild("btn_cleanup"), "miniui.GButton"),
    totalSpace = tolua.cast(item_total:getChild("text_txt"), "miniui.GRichTextField"),
    cacheSpace = tolua.cast(item_cache:getChild("text_txt"), "miniui.GRichTextField"),
    skinAvatarSpace = tolua.cast(item_skinavatar:getChild("text_txt"), "miniui.GRichTextField"),
    mapSpace = tolua.cast(item_map:getChild("text_txt"), "miniui.GRichTextField")
  }
  _DebugLog("\232\142\183\229\143\150\229\133\131\228\187\182", self.widgets)
end

function CleanCacheView:setTotalSpace(num)
  self.widgets.totalSpace:setText(_spaceStr(num))
end

function CleanCacheView:setCacheSpace(num)
  self.widgets.cacheSpace:setText(_spaceStr(num))
end

function CleanCacheView:setSkinAvatarSpace(num)
  self.widgets.skinAvatarSpace:setText(_spaceStr(num))
end

function CleanCacheView:setMapSpace(num)
  self.widgets.mapSpace:setText(_spaceStr(num))
end

function CleanCacheView:showWaiting(bShowWaiting)
  self._controller:setSelectedIndex(bShowWaiting and _CTRL_STATUS.LOOKUP or _CTRL_STATUS.NORMAL)
end

function CleanCacheView:isShowWaiting()
  return self._controller:getSelectedIndex() == _CTRL_STATUS.LOOKUP
end

return CleanCacheView
