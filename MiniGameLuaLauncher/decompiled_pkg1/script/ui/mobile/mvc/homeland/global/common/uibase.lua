local mnw = _G.mnw_my_global
local interface = mnw.interface
local UiBase = {}

function UiBase:baseConstructor(ui)
  self.uiBaseTable = {
    root = ui,
    layout = {width = 0, height = 0},
    uiCache = {}
  }
  self.uiRootName = ui:GetName()
  self.uiBaseTable.root = ui
  self.uiBaseTable.layout.width = self.uiBaseTable.root:GetRealWidth()
  self.uiBaseTable.layout.height = self.uiBaseTable.root:GetRealHeight()
end

function UiBase:hello()
  self:my_print(tostring(self.__cls__) .. "|" .. tostring(self.uiBaseTable.root and self.uiBaseTable.root:GetName()) .. "|" .. "hello..")
end

function UiBase:uiRoot()
  return self.uiBaseTable.root
end

function UiBase:uiCache()
  return self.uiBaseTable.uiCache
end

function UiBase:DoCacheAllUi(uiAbsNameList)
  self.uiBaseTable.uiCache = interface:cacheAllUi(uiAbsNameList)
end

function UiBase:uiHeight()
  return self.uiBaseTable.layout.height
end

function UiBase:setUiHeight(height)
  self.uiBaseTable.layout.height = height
end

function UiBase:uiWidth()
  return self.uiBaseTable.layout.width
end

function UiBase:setUiWidth(width)
  self.uiBaseTable.layout.width = width
end

local cls = class.define("UiBase", UiBase, class.interface)
mnw:SetG("UiBase", cls)
