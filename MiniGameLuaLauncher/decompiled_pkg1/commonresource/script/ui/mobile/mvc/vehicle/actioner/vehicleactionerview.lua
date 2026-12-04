local VehicleActionerView = Class("VehicleActionerView", ClassList.UIBaseView)

function VehicleActionerView:Create(param)
  return ClassList.VehicleActionerView.new(param)
end

function VehicleActionerView:Init()
  print("VehicleActionerView Init:")
  self.helpFrame = getglobal("CommonHelpFrame1")
  self.helpFrameContent = getglobal("CommonHelpFrame1BoxContent")
  self.mainboxPlane = getglobal("VehicleActionerMainBoxPlane")
  self.mainbox = getglobal("VehicleActionerMainBox")
  self.setangleframe = self:GetChild("SetAngle")
  self.anglebar = self:GetChild("SetAngleBar")
  self.anglearrow = self:GetChild("SetAngleArrow")
  self.anglesliderpro = self:GetChild("SetAngleSliderPro")
  self.anglesliderbkg = self:GetChild("SetAngleSliderBkg")
  self.anglesliderval = self:GetChild("SetAngleVal")
  self.setropeframe = self:GetChild("SetRope")
  self.ropeArrow = self:GetChild("SetRopeArrow")
  self.ropeBar = self:GetChild("SetRopeBar")
  self.ropePro = self:GetChild("SetRopeSliderPro")
  self.ropeBkg = self:GetChild("SetRopeSliderBkg")
  self.ropeVal = self:GetChild("SetRopeVal")
  self.runtimeBar = self:GetChild("ModelScaleBar")
  self.runtimeBarPro = self:GetChild("ModelScaleBarPro")
  self.runtimeValFont = self:GetChild("ModelScaleVal")
  self.loopTick = self:GetChild("LoopBtnTick")
  getglobal("VehicleActionerLoopBtnName"):SetText(GetS(12302))
end

function VehicleActionerView:Refresh(parttable, isloop, perruntime)
  self.runtimeBar:SetValue(tonumber(perruntime))
  if not isloop then
    self.loopTick:Hide()
  else
    self.loopTick:Show()
  end
  for i = 1, self.define.MAX_COLUMN_NUM do
    local partBtn = getglobal("VehicleActionerC" .. i)
    local icon = self:GetChild("Icon", partBtn)
    local text = self:GetChild("Num", partBtn)
    if i <= #parttable then
      SetItemIcon(icon, parttable[i].id)
      print("VehicleActionerView:Refresh", parttable[i].id)
      text:SetText(tostring(i))
      partBtn:Show()
    else
      partBtn:Hide()
    end
  end
end

function VehicleActionerView:CloseSetAngleFrame_UI()
  if self.setangleframe:IsShown() then
    self.setangleframe:Hide()
    self.mainbox:setInputTransparent(false)
    self.mainbox:setDealMsg(true)
  elseif self.setropeframe:IsShown() then
    self.setropeframe:Hide()
    self.mainbox:setInputTransparent(false)
    self.mainbox:setDealMsg(true)
  end
end

function VehicleActionerView:ShowHelpFrame()
  self.helpFrame:Show()
  self.helpFrameContent:SetText(GetS(12304), 61, 69, 70)
end

function VehicleActionerView:RunTimeOnValueChanged_UI()
  local max_width = self.runtimeBar:GetWidth()
  local max_value = self.runtimeBar:GetMaxValue()
  local min_value = self.runtimeBar:GetMinValue()
  local value = self.runtimeBar:GetValue()
  local width = max_width * ((value - min_value) / (max_value - min_value))
  self.runtimeBarPro:ChangeTexUVWidth(width)
  self.runtimeBarPro:SetWidth(width)
  value = string.format("%.1f", value)
  self.runtimeValFont:SetText(value .. GetS(6283))
end

function VehicleActionerView:UpdateSetAngleFrameBar()
  getglobal("VehicleActionerSetAngleText1"):SetText(self.anglebar:GetMinValue() .. "\194\176")
  getglobal("VehicleActionerSetAngleText2"):SetText(self.anglebar:GetMaxValue() .. "\194\176")
  getglobal("VehicleActionerSetAngleText3"):SetText((self.anglebar:GetMaxValue() + self.anglebar:GetMinValue()) / 2 .. "\194\176")
end

function VehicleActionerView:LoopBtnClicked_UI(isloop)
  if not isloop then
    self.loopTick:Hide()
  else
    self.loopTick:Show()
  end
end

function VehicleActionerView:UpdateFrameAfterChooseUnit(info, btnname, column)
  self.anglebar:SetValueStep(15)
  self.anglebar:SetMaxValue(360)
  self.anglebar:SetMinValue(-360)
  if info.id == BLOCK_MECHA_ROTATE or info.id == BLOCK_REVOLUTE_JOINT or info.id == BLOCK_JOINT_T_REVOLUTE then
    self:CloseSetAngleFrame_UI()
    self.mainbox:setInputTransparent(true)
    self.setangleframe:Show()
    self.anglearrow:SetPoint("top", btnname, "bottom", 0, -8)
    if column <= 4 then
      self.setangleframe:SetPoint("topleft", btnname, "bottom", -40, 11)
    else
      self.setangleframe:SetPoint("topright", btnname, "bottom", 40, 11)
    end
    self.anglebar:SetValue(info.value)
    self.mainbox:setDealMsg(false)
    if info.id == BLOCK_JOINT_T_REVOLUTE then
      self.anglebar:SetMaxValue(90)
      self.anglebar:SetMinValue(-90)
      self.anglebar:SetValueStep(15)
    end
  elseif BLOCK_MECHA_SLIDER == info.id or info.id == BLOCK_PRISMATIC_JOINT then
    self:CloseSetAngleFrame_UI()
    local icon = getglobal(btnname .. "Icon")
    if info.value == 0 then
      icon:SetTexUV("btn_instruct_h")
    elseif info.value == 1 then
      icon:SetTexUV("btn_instruct_n")
    end
  elseif info.id == BLOCK_JOINT_ARM_PRISMATIC then
    self.ropeBar:SetMaxValue(15)
    self.ropeBar:SetMinValue(0)
    self.ropeBar:SetValueStep(1)
    self:CloseSetAngleFrame_UI()
    self.mainbox:setInputTransparent(true)
    self.setropeframe:Show()
    self.ropeArrow:SetPoint("top", btnname, "bottom", 0, -3)
    if column <= 4 then
      self.setropeframe:SetPoint("topleft", btnname, "bottom", -40, 11)
    else
      self.setropeframe:SetPoint("topright", btnname, "bottom", 40, 11)
    end
    self.ropeBar:SetValue(info.value)
    self.mainbox:setDealMsg(false)
  end
end

function VehicleActionerView:AngleBarOnValueChanged_UI(value, curBtnInfo)
  self.anglesliderpro:ChangeTexUVWidth(math.abs(value) / 2)
  if curBtnInfo.id == BLOCK_MECHA_ROTATE then
    self.anglesliderpro:SetWidth(math.abs(value) / 2)
  end
  if curBtnInfo.id == BLOCK_JOINT_T_REVOLUTE then
    self.anglesliderpro:SetWidth(math.abs(value) * 2)
  end
  self.anglesliderval:SetText(tostring(value) .. "\194\176")
  if value < 0 then
    self.anglesliderpro:SetPoint("right", self.anglesliderbkg:GetName(), "center", 0, 0)
    self.anglesliderpro:SetTextureTemplate("TemplateBkg17")
  else
    self.anglesliderpro:SetPoint("left", self.anglesliderbkg:GetName(), "center", 0, 0)
    self.anglesliderpro:SetTextureTemplate("TemplateBkg81")
  end
end

function VehicleActionerView:RopeBarOnValeChanged_UI(value, curBtnInfo)
  self.ropePro:ChangeTexUVWidth(math.abs(value))
  self.ropePro:SetWidth(math.abs(value) * 24)
  self.ropeVal:SetText(tostring(value))
  self.ropePro:SetPoint("left", self.ropeBkg:GetName(), "left", 0, 0)
  self.ropePro:SetTextureTemplate("TemplateBkg17")
end

function VehicleActionerView:InitListViewFrame()
  local listWidth = self.mainbox:GetRealWidth2()
  local listHeight = self.mainbox:GetRealHeight2()
  self.mainbox:initData(listWidth, listHeight, 64, 1, true)
end

function VehicleActionerView:UpdatePartCell_UI(index, data, banmap)
  local index = index + 1
  local templateName = "VehicleActionerRowTemplate"
  local cell, uiIndex = self.mainbox:dequeueCell(0)
  if cell == nil then
    local itemName = self.mainbox:GetName() .. "Btn" .. uiIndex
    local tableViewName = self.mainbox:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", itemName, templateName, tableViewName)
  end
  cell:Show()
  cell:SetClientID(index)
  self:UpdatePartCellInfo(index, data, cell, banmap)
  return cell
end

function VehicleActionerView:UpdatePartCellInfo(index, rowsdata, rowframe, banmap)
  if banmap[index] == nil then
  end
  local isBan = self.define.BanState.Baned == banmap[index] and true or false
  local indexBtn = self:GetChild("IndexBtn", rowframe)
  local numtext = self:GetChild("ActiveBtnNum", indexBtn)
  local indexBkg = self:GetChild("ActiveBtnBkg", indexBtn)
  numtext:SetText(tostring(index))
  if isBan then
    indexBkg:SetTexUV("btn_instruct_num_d")
  else
    indexBkg:SetTexUV("btn_instruct_num")
  end
  for i = 1, self.define.MAX_COLUMN_NUM do
    local onebtn = self:GetChild("Btn" .. i, rowframe)
    local onerow = rowsdata[i]
    if onerow ~= nil then
      onebtn:Show()
      local angle = self:GetChild("Btn" .. i .. "BtnAngleIcon", rowframe)
      local angletext = self:GetChild("Btn" .. i .. "Text", rowframe)
      local arrow = self:GetChild("Btn" .. i .. "BtnArrow", rowframe)
      local rotateicon = self:GetChild("Btn" .. i .. "BtnRotateIcon", rowframe)
      local icon = self:GetChild("Btn" .. i .. "BtnIcon", rowframe)
      local RopeText = self:GetChild("Btn" .. i .. "BtnRopeText", rowframe)
      if onerow.id == BLOCK_MECHA_SLIDER or onerow.id == BLOCK_PRISMATIC_JOINT then
        rotateicon:SetSize(50, 52)
        RopeText:Hide()
        angletext:Hide()
        arrow:Hide()
        angle:Hide()
        rotateicon:Hide()
        icon:Show()
        icon:SetTextureHuiresXml("ui/mobile/texture2/outgame.xml")
        if onerow.val[index] == 0 then
          icon:SetTexUV("btn_instruct_n")
        elseif onerow.val[index] == 1 then
          icon:SetTexUV("btn_instruct_h")
        end
      elseif onerow.id == BLOCK_MECHA_ROTATE or onerow.id == BLOCK_REVOLUTE_JOINT then
        self:GetChild("SetAngleTitle"):SetText(GetS(12331))
        self:GetChild("SetAngleText1"):SetText(-360)
        self:GetChild("SetAngleText2"):SetText(360)
        arrow:SetPoint("top", self:GetChild("Btn" .. i, rowframe):GetName(), "top", 0, 10)
        angle:SetPoint("top", self:GetChild("Btn" .. i, rowframe):GetName(), "top", 0, 0)
        rotateicon:SetTextureHuiresXml("ui/mobile/texture0/outgame.xml")
        rotateicon:SetTexUV("btn_order_n")
        angle:SetTextureHuiresXml("ui/mobile/texture0/outgame.xml")
        angle:SetDrawType(7)
        rotateicon:SetSize(50, 52)
        angle:SetSize(50, 52)
        arrow:SetSize(30, 30)
        RopeText:Hide()
        icon:Hide()
        angletext:Show()
        rotateicon:Show()
        angletext:SetText(onerow.val[index] .. "\194\176")
        angle:SetPoint("center", self:GetChild("Btn" .. i, rowframe):GetName(), "center", 0, -11)
        local value = onerow.val[index] / 360
        if 0 < value then
          angle:Show()
          angle:SetProgressValue(value)
          angle:SetTexUV("img_order_color_b")
          angle:setUvType(0)
        elseif value < 0 then
          angle:Show()
          angle:SetProgressValue(value)
          angle:SetTexUV("img_order_color_o")
          angle:setUvType(4)
        else
          angle:Hide()
        end
        arrow:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
        arrow:SetTexUV("icon_return_white")
        if onerow.val[index] == 0 then
          arrow:Hide()
        else
          arrow:Show()
          if value < 0 then
            arrow:setUvType(4)
          else
            arrow:setUvType(0)
          end
        end
      elseif onerow.id == BLOCK_JOINT_ARM_PRISMATIC then
        rotateicon:SetTextureHuiresXml("ui/mobile/texture0/vehicle.xml")
        rotateicon:SetTexUV("btn_order3_n")
        rotateicon:SetSize(50, 32)
        angle:SetPoint("left", self:GetChild("Btn" .. i, rowframe):GetName(), "left", 0, -11)
        icon:Hide()
        arrow:Hide()
        angletext:Hide()
        rotateicon:Show()
        RopeText:Show()
        RopeText:SetPoint("top", self:GetChild("Btn" .. i, rowframe):GetName(), "top", 0, 13)
        RopeText:SetText(onerow.val[index])
        local value = onerow.val[index] / 15
        if 0 < value then
          angle:setUvType(0)
          angle:Show()
          angle:SetSize(50 * value, 32)
          angle:SetTextureHuiresXml("ui/mobile/texture0/vehicle.xml")
          angle:SetDrawType(0)
          angle:SetTexUV("img_order3_color_b")
        else
          angle:Hide()
        end
      elseif onerow.id == BLOCK_JOINT_T_REVOLUTE then
        self:GetChild("SetAngleText1"):SetText(-90)
        self:GetChild("SetAngleText2"):SetText(90)
        self:GetChild("SetAngleTitle"):SetText(GetS(12330))
        rotateicon:SetTextureHuiresXml("ui/mobile/texture0/vehicle.xml")
        rotateicon:SetTexUV("btn_order2_n")
        angle:SetTextureHuiresXml("ui/mobile/texture0/outgame.xml")
        angle:SetDrawType(7)
        rotateicon:SetSize(50, 27)
        angle:SetSize(50, 52)
        RopeText:Hide()
        icon:Hide()
        angletext:Show()
        rotateicon:Show()
        angletext:SetText(onerow.val[index] .. "\194\176")
        local value = onerow.val[index] / 360
        angle:SetPoint("center", self:GetChild("Btn" .. i, rowframe):GetName(), "center", 0, 3)
        if 0 < value then
          angle:Show()
          angle:SetProgressValue(value)
          angle:SetTexUV("img_order_color_b")
          angle:setUvType(0)
        elseif value < 0 then
          angle:Show()
          angle:SetProgressValue(value)
          angle:SetTexUV("img_order_color_o")
          angle:setUvType(4)
        else
          angle:Hide()
        end
        arrow:SetTextureHuiresXml("ui/mobile/texture0/vehicle.xml")
        arrow:SetTexUV("icon_return2_white")
        arrow:SetSize(20, 10)
        arrow:SetPoint("top", self:GetChild("Btn" .. i, rowframe):GetName(), "top", 0, 25)
        if onerow.val[index] == 0 then
          arrow:Hide()
        else
          arrow:Show()
          if value < 0 then
            arrow:setUvType(4)
          else
            arrow:setUvType(0)
          end
        end
      end
      if isBan then
        icon:SetGray(true)
        rotateicon:SetGray(true)
        arrow:SetGray(true)
        angle:SetGray(true)
        angletext:SetBlendAlpha(0.3)
      else
        icon:SetGray(false)
        rotateicon:SetGray(false)
        arrow:SetGray(false)
        angle:SetGray(false)
        angletext:SetBlendAlpha(1)
      end
    else
      onebtn:Hide()
    end
  end
end
