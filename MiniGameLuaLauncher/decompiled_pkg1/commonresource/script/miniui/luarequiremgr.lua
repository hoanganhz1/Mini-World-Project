local LuaRequireMgr = Class("LuaRequireMgr")
local instance

function LuaRequireMgr:GetInst()
  if instance == nil then
    instance = ClassList.LuaRequireMgr.instance()
  end
  return instance
end

function LuaRequireMgr:Init()
  self:InitRequires()
end

function LuaRequireMgr:InitRequires()
  self:InitStartUpRequires()
  self:InitStartLoadingRequires()
  self:InitEnterLobbyRequires()
  self:InitMapLoadingRequires()
  self:InitUIModuleRequires()
end

function LuaRequireMgr:InitStartUpRequires()
  self.startUpRequires = {}
end

function LuaRequireMgr:StartUpRequire()
  for i = 1, #self.startUpRequires do
    table.insert(g_LuaPreLoadMgr.LoadInLoadingLuas, self.startUpRequires[i])
  end
end

function LuaRequireMgr:InitStartLoadingRequires()
  self.startLoadingRequires = {}
end

function LuaRequireMgr:StartLoadingRequire()
  for i = 1, #self.startLoadingRequires do
    table.insert(g_LuaPreLoadMgr.NeedToLoadLuas, self.startLoadingRequires[i])
  end
end

function LuaRequireMgr:InitEnterLobbyRequires()
  self.enterLobbyRequires = {}
end

function LuaRequireMgr:EnterLobbyRequire()
  for i = 1, #self.enterLobbyRequires do
    require(self.enterLobbyRequires[i])
  end
end

function LuaRequireMgr:InitMapLoadingRequires()
  self.mapLoadingRequires = {}
end

function LuaRequireMgr:MapLoadingRequire()
  for i = 1, #self.mapLoadingRequires do
    require(self.mapLoadingRequires[i])
  end
end

function LuaRequireMgr:GetUIPath(uiName)
  return self.uiModuleRequires[uiName]
end

function LuaRequireMgr:CheckRequireUIScripts(luaName)
  local uiName = string.gsub(luaName, "AutoGen", "")
  if not self.uiAlreadyRequireList[uiName] then
    self:RequireExtraScripts(uiName)
    self:RequireScripts(uiName)
    self.uiAlreadyRequireList[uiName] = true
  end
end

function LuaRequireMgr:RequireExtraScripts(uiName)
  if self.uiModuleExtraRequires[uiName] then
    local list = self.uiModuleExtraRequires[uiName]
    for i = 1, #list do
      require(list[i])
    end
  end
end

function LuaRequireMgr:RequireScripts(uiName)
  local uiPath = self:GetUIPath(uiName)
  if uiPath then
    require(uiPath .. "/" .. uiName .. "Ctrl.lua")
    require(uiPath .. "/" .. uiName .. "Model.lua")
    require(uiPath .. "/" .. uiName .. "View.lua")
    require(uiPath .. "/" .. uiName .. "AutoGen.lua")
  end
end

function LuaRequireMgr:InitUIModuleRequires()
  self.uiAlreadyRequireList = {}
  self.uiModuleExtraRequires = {}
  self.uiModuleRequires = {}
  self.uiModuleRequireInsts = {}
  if ClassList.CommonUIRequireHelper then
    self.uiModuleRequireInsts.CommonUIRequireHelper = ClassList.CommonUIRequireHelper.new()
    local registerUiModules = self.uiModuleRequireInsts.CommonUIRequireHelper:RegisterUIModuleRequires()
    self:GetRequires(registerUiModules)
  end
  if ClassList.UIRequireHelper then
    self.uiModuleRequireInsts.UIRequireHelper = ClassList.UIRequireHelper.new()
    local registerUiModules = self.uiModuleRequireInsts.UIRequireHelper:RegisterUIModuleRequires()
    self:GetRequires(registerUiModules)
  end
end

function LuaRequireMgr:GetRequires(uiModules)
  local uiRequirePath = "miniui/helper/uiRequire/module/"
  for i = 1, #uiModules do
    local uiModuleInstName = uiModules[i].name .. "UIRequire"
    local uiModulePath = uiRequirePath .. uiModuleInstName
    require(uiModulePath)
    if ClassList[uiModuleInstName] then
      local inst = ClassList[uiModuleInstName].new()
      if inst.GetStartUpRequires then
        local startUpRequires = inst:GetStartUpRequires()
        if startUpRequires then
          for j = 1, #startUpRequires do
            table.insert(self.startUpRequires, startUpRequires[j])
          end
        end
      end
      if inst.GetStartLoadingRequires then
        local startLoadingRequires = inst:GetStartLoadingRequires()
        if startLoadingRequires then
          for j = 1, #startLoadingRequires do
            table.insert(self.startLoadingRequires, startLoadingRequires[j])
          end
        end
      end
      if inst.GetEnterLobbyRequires then
        local enterLobbyRequires = inst:GetEnterLobbyRequires()
        if enterLobbyRequires then
          for j = 1, #enterLobbyRequires do
            table.insert(self.enterLobbyRequires, enterLobbyRequires[j])
          end
        end
      end
      if inst.GetMapLoadingRequires then
        local mapLoadingRequires = inst:GetMapLoadingRequires()
        if mapLoadingRequires then
          for j = 1, #mapLoadingRequires do
            table.insert(self.mapLoadingRequires, mapLoadingRequires[j])
          end
        end
      end
      if inst.GetUIModuleRequires then
        local uiModuleRequires = inst:GetUIModuleRequires()
        if uiModuleRequires then
          for k, v in pairs(uiModuleRequires) do
            self.uiModuleRequires[k] = v
          end
        end
      end
      if inst.GetUIModuleExtraRequires then
        local uiModuleExtraRequires = inst:GetUIModuleExtraRequires()
        if uiModuleExtraRequires then
          for k, v in pairs(uiModuleExtraRequires) do
            if not self.uiModuleExtraRequires[k] then
              self.uiModuleExtraRequires[k] = {}
            end
            for j = 1, #v do
              table.insert(self.uiModuleExtraRequires[k], v[j])
            end
          end
        end
      end
    end
  end
end
