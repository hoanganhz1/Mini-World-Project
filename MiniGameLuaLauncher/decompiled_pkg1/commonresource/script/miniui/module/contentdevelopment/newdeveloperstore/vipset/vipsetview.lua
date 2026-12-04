local VipSetView = Class("VipSetView", ClassList.UIBaseView)

function VipSetView:Create(param)
  return ClassList.VipSetView.new(param)
end

function VipSetView:Init(param)
  self.super:Init(param)
end

function VipSetView:InitView()
  local scence = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  self.root:addRelation(scence, Size_RelationType)
  self.root:SetFrameStrata(FS_HIGH)
  self.root:SetFrameLevel(1012)
  self.widgets.styleCtrl = self.root:getChild("n1"):getController("c1")
  self.widgets.submitText = self.widgets.n1Submit:getChild("title")
  self.widgets.submitText:setText(GetS(23080))
end

function VipSetView:GetInfoEds()
  local inpus = {
    self.widgets.input11,
    self.widgets.input12,
    self.widgets.input13,
    self.widgets.input21,
    self.widgets.input22,
    self.widgets.input23,
    self.widgets.input31,
    self.widgets.input32,
    self.widgets.input33
  }
  return inpus
end

function VipSetView:GetInfoDesc()
  return self.widgets.desc
end

function VipSetView:SetParam(Param)
  local vipinfo = Param.Vipinfo
  local isNull = true
  if vipinfo then
    if next(vipinfo) ~= nil then
      self.widgets.styleCtrl:setSelectedIndex(1)
      local info = safe_string2table(vipinfo.info)
      local inputs = self:GetInfoEds()
      for k, v in pairs(info) do
        local editinput = inputs[k]:getChild("m1_input")
        local contrl = inputs[k]:getController("c1")
        local filterStr = DefMgr:filterString(v, true)
        if filterStr ~= v or FilterMgr.GetFilterScore(v) then
          editinput:setText(filterStr)
        else
          editinput:setText(v)
        end
        if v ~= "" then
          contrl:setSelectedIndex(1)
        end
      end
      local descedit = self.widgets.desc:getChild("m1_input")
      local contrl = self.widgets.desc:getController("c1")
      local filterStr = DefMgr:filterString(vipinfo.desc, true)
      if filterStr ~= vipinfo.desc or FilterMgr.GetFilterScore(vipinfo.desc) then
        descedit:setText(filterStr)
      else
        descedit:setText(vipinfo.desc)
      end
      if vipinfo.desc ~= "" then
        contrl:setSelectedIndex(1)
      end
      if vipinfo.updown == 1 then
        self.widgets.switch:setSelected(true)
      else
        self.widgets.switch:setSelected(false)
      end
      isNull = false
    else
      self.widgets.switch:setSelected(true)
      self.widgets.n1Submit:setGrayed(true)
      self.widgets.n1Submit:setTouchable(false)
    end
  end
  if isNull then
    self.widgets.styleCtrl:setSelectedIndex(0)
  end
end

function VipSetView:GetSetType()
  local inputs = self:GetInfoEds()
  local infos = {}
  local text = ""
  local edit
  local Currentline = 1
  local NUllCount = 0
  local NUllLines = {}
  local index = 1
  for k, v in pairs(inputs) do
    edit = v:getChild("m1_input")
    text = edit:getText()
    text = string_trim(text)
    if text == "" then
      NUllCount = NUllCount + 1
    end
    index = index + 1
    if index == 4 then
      index = 1
      if NUllCount == 3 then
        table.insert(NUllLines, Currentline)
      end
      NUllCount = 0
      Currentline = Currentline + 1
    end
    table.insert(infos, text)
  end
  local stype = 0
  if #NUllLines == 3 then
    stype = -1
  elseif #NUllLines == 2 then
    stype = 0
  elseif #NUllLines == 1 then
    stype = 1
  else
    stype = 2
  end
  return stype
end

function VipSetView:GetInfos()
  local inputs = self:GetInfoEds()
  local infos = {}
  local text = ""
  local edit
  for k, v in pairs(inputs) do
    edit = v:getChild("m1_input")
    text = edit:getText()
    text = string_trim(text)
    table.insert(infos, text)
  end
  text = TableToStr(infos)
  return text
end

function VipSetView:GetUploadStyle()
  local result = 2
  if self.widgets.switch:isSelected() then
    result = 1
  end
  return tostring(result)
end

function VipSetView:GetDesc()
  local text = ""
  text = self.widgets.desc:getChild("m1_input"):getText()
  text = string_trim(text)
  if text == "" then
    text = GetS(23150)
  end
  return text
end

function VipSetView:CheckInput()
  local inputs = self:GetInfoEds()
  local notnullcount = 0
  for k, v in pairs(inputs) do
    local editinput = v:getChild("m1_input")
    local text = editinput:getText()
    if text ~= "" then
      notnullcount = notnullcount + 1
    end
  end
  if notnullcount ~= 0 then
    self.widgets.n1Submit:setGrayed(false)
    self.widgets.n1Submit:setTouchable(true)
  else
    self.widgets.n1Submit:setGrayed(true)
    self.widgets.n1Submit:setTouchable(false)
  end
end
