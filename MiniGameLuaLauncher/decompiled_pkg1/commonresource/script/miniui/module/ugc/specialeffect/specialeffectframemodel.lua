local SpecialEffectFrameModel = ClassEx("SpecialEffectFrameModel", ClassList.UIBaseModel)

function SpecialEffectFrameModel:Create(param)
  return ClassList.SpecialEffectFrameModel.new(param)
end

function SpecialEffectFrameModel:Init()
  self:ReSet()
  self.data = {
    Library = {
      Type = 7,
      TitleStrID = 15350,
      Class = {}
    },
    UILibrary = {
      Type = 12,
      TitleStrID = 13077,
      Class = {}
    }
  }
end

function SpecialEffectFrameModel:ReSet()
  self.curLibrary = nil
  self.curLibraryType = 0
  self.curClassIndex = 1
  self.curSelectID = 0
end

function SpecialEffectFrameModel:SelectLibrary()
  self:ReSet()
  self:LoadDefFromCSV()
  self.curLibraryType = 7
  self.curLibrary = self.data.Library
  return self.curLibrary
end

function SpecialEffectFrameModel:GetCurLibrary()
  return self.curLibrary
end

function SpecialEffectFrameModel:SetClass(tabIndex)
  self.curClassIndex = tabIndex
end

function SpecialEffectFrameModel:LoadDefFromCSV()
  local curLibrary = self.data.Library
  local Type = 7
  local num = DefMgr:getTriggerResourceTypeDefNum() or 0
  for i = 1, num do
    local def = DefMgr:getTriggerResourceTypeDefByIndex(i - 1)
    if def and Type == def.Type and def.Class and 0 < def.Class then
      curLibrary.Class[def.Class] = {}
      curLibrary.Class[def.Class].TabBtnStrID = def.NameId
      curLibrary.Class[def.Class].IDList = {}
      curLibrary.Class[def.Class].defList = {}
    end
  end
  local num = DefMgr:getParticleDefNum()
  if 0 < num then
    for i = 1, num do
      local def = DefMgr:getParticleDefByIndex(i - 1)
      if def and 0 < def.TriggerType and 0 < def.Type and curLibrary.Class[def.Type] then
        local classType = def.Type
        table.insert(curLibrary.Class[classType].IDList, def.ID)
        local defStruct = {
          ID = 0,
          Name = "",
          iconPath = "",
          objDef = nil,
          SetIconFunc = nil
        }
        defStruct.ID = def.ID
        defStruct.Name = def.Name
        defStruct.EffectName = def.EffectName
        defStruct.PlayMode = def.PlayMode
        defStruct.objDef = def
        
        function defStruct:SetIconFunc(icon)
          local path = "ui/particlesicons/" .. self.objDef.IconName .. ".png"
          icon:setIcon(path)
          icon:setSize(76, 76)
        end
        
        table.insert(curLibrary.Class[classType].defList, defStruct)
      end
    end
  end
end

function SpecialEffectFrameModel:SetCurSelectID(index)
  local curLibrary = self.curLibrary
  if curLibrary and curLibrary.Class then
    local Class = curLibrary.Class[self.curClassIndex]
    if Class then
      self.curSelectID = Class.IDList[index]
      return self.curSelectID
    end
  end
  return 0
end

function SpecialEffectFrameModel:GetCurSelectID()
  return self.curSelectID
end

function SpecialEffectFrameModel:InitUILibrary()
  self:ReSet()
  self.data.UILibrary.Class = {}
  self.data.UILibrary.Class[1] = {}
  self.data.UILibrary.Class[1].TabBtnStrID = 13077
  local IDList = {}
  local defList = {}
  GetInst("UIEditorModelManager"):initMapLibrary()
  local datas = GetInst("UIEditorModelManager"):getMapModel()
  for key, value in pairs(datas) do
    local id = value:getUiid()
    table.insert(IDList, id)
    local defStruct = {
      ID = id,
      Name = value:getName(),
      iconPath = value:getPicPath(),
      SetIconFunc = nil,
      isUIlibrary = true
    }
    
    function defStruct:SetIconFunc(icon)
      local path = defStruct.iconPath
      if path == nil or path == "" then
        path = "ui/mobile/texture0/bigtex/cjk_tydt02.png"
      end
      icon:setIcon(path)
      icon:setSize(76, 42)
    end
    
    table.insert(defList, defStruct)
  end
  self.data.UILibrary.Class[1].IDList = IDList
  self.data.UILibrary.Class[1].defList = defList
  self.curLibraryType = 12
  self.curLibrary = self.data.UILibrary
  return self.curLibrary
end
