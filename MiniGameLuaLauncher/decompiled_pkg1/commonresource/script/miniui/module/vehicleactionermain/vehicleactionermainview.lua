local vehicleActionerMainView = Class("vehicleActionerMainView", ClassList.UIBaseView)

function vehicleActionerMainView:Create(param)
  return ClassList.vehicleActionerMainView.new(param)
end

function vehicleActionerMainView:Init(param)
  self.super:Init(param)
  if self.root then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(10)
  end
end

function vehicleActionerMainView:InitView()
  self.mainbox = self.root:getChild("list_box")
  self.setangleframe = self.root:getChild("node_setAngle")
  self.anglebar = self.widgets.setAngleSlider
  self.anglesliderval = self.root:getChild("lbl_setAngleVal")
  self.setropeframe = self.root:getChild("node_setRope")
  self.setRopeSlider = self.widgets.setRopeSlider
  self.ropeVal = self.root:getChild("lbl_setRopeVal")
  self.runtimeValFont = self.root:getChild("lbl_modelScaleVal")
  self.btn_loop = self.root:getChildByPath("btn_loop")
end

function vehicleActionerMainView:Refresh(parttable, isloop, perruntime)
  self.widgets.setScaleSlider:setValue(tonumber(perruntime / self.define.scaleSliderCmd.unit))
  if not isloop then
    self.btn_loop:setSelected(false)
  else
    self.btn_loop:setSelected(true)
  end
  for i = 1, self.define.MAX_COLUMN_NUM do
    local partBtn = self.root:getChild("vehicleActionerC" .. i)
    local icon = partBtn:getChild("ld_icon")
    local text = partBtn:getChild("lbl_num")
    if i <= #parttable then
      MiniuiSetItemIcon(parttable[i].id, icon)
      text:setText(tostring(i))
      partBtn:setVisible(true)
    else
      partBtn:setVisible(false)
    end
  end
end

function vehicleActionerMainView:CloseSetFrame_UI()
  if self.setangleframe then
    self.setangleframe:setVisible(false)
  end
  if self.setropeframe then
    self.setropeframe:setVisible(false)
  end
  self.widgets.btn_empty:setVisible(false)
end

function vehicleActionerMainView:RunTimeOnValueChanged_UI(changeValue)
  self.runtimeValFont:setText(changeValue .. GetS(6283))
end

function vehicleActionerMainView:LoopBtnClicked_UI(isloop)
  if not isloop then
    self.btn_loop:setSelected(false)
  else
    self.btn_loop:setSelected(true)
  end
end

function vehicleActionerMainView:UpdateFrameAfterChooseUnit(obj, info, btnname, column)
  if info.id == BLOCK_MECHA_ROTATE or info.id == BLOCK_REVOLUTE_JOINT or info.id == BLOCK_JOINT_T_REVOLUTE then
    self.root:getChild("lbl_setAngleTitle"):setText(GetS(12331))
    self.root:getChild("lbl_setAngleText1"):setText(self.define.angleSliderCmd_360.min .. "\194\176")
    self.root:getChild("lbl_setAngleText2"):setText(self.define.angleSliderCmd_360.max .. "\194\176")
    local value = info.value / self.define.angleSliderCmd_360.unit + self.define.angleSliderCmd_360.max / self.define.angleSliderCmd_360.unit
    self.anglebar:setMax(self.define.angleSliderCmd_360.max / self.define.angleSliderCmd_360.unit * 2)
    self.anglebar:setMin(0)
    self.anglebar:setValue(value)
    if info.id == BLOCK_JOINT_T_REVOLUTE then
      self.root:getChild("lbl_setAngleTitle"):setText(GetS(12330))
      self.root:getChild("lbl_setAngleText1"):setText(self.define.angleSliderCmd_90.min .. "\194\176")
      self.root:getChild("lbl_setAngleText2"):setText(self.define.angleSliderCmd_90.max .. "\194\176")
      value = info.value / self.define.angleSliderCmd_90.unit + self.define.angleSliderCmd_90.max / self.define.angleSliderCmd_90.unit
      self.anglebar:setMax(self.define.angleSliderCmd_90.max / self.define.angleSliderCmd_90.unit * 2)
      self.anglebar:setMin(0)
      self.anglebar:setValue(value)
    end
    self:AngleBarOnValueChanged_UI(info.value, info)
    self.setangleframe:setVisible(true)
    self.widgets.btn_empty:setVisible(true)
    local icon_setAngleArrow_left = self.root:getChild("icon_setAngleArrow_left")
    local icon_setAngleArrow_right = self.root:getChild("icon_setAngleArrow_right")
    local offset
    local pos = obj:localToGlobal({x = 0, y = 0})
    local localPos = self.root:localToGlobal({0, 0})
    if column <= 4 then
      offset = {x = -16, y = 50}
      icon_setAngleArrow_left:setVisible(true)
      icon_setAngleArrow_right:setVisible(false)
    else
      offset = {x = -577, y = 50}
      icon_setAngleArrow_left:setVisible(false)
      icon_setAngleArrow_right:setVisible(true)
    end
    self.setangleframe:setPosition(pos.x - localPos.x + offset.x, pos.y - localPos.y + offset.y)
  elseif info.id == BLOCK_JOINT_ARM_PRISMATIC then
    self.setRopeSlider:setValue(info.value)
    self:RopeBarOnValeChanged_UI(info.value)
    self.setropeframe:setVisible(true)
    self.widgets.btn_empty:setVisible(true)
    local icon_setRopeArrow_left = self.root:getChild("icon_setRopeArrow_left")
    local icon_setRopeArrow_right = self.root:getChild("icon_setRopeArrow_right")
    local offset
    local pos = obj:localToGlobal({x = 0, y = 0})
    local localPos = self.root:localToGlobal({0, 0})
    if column <= 4 then
      offset = {x = -18, y = 50}
      icon_setRopeArrow_left:setVisible(true)
      icon_setRopeArrow_right:setVisible(false)
    else
      offset = {x = -569, y = 50}
      icon_setRopeArrow_left:setVisible(false)
      icon_setRopeArrow_right:setVisible(true)
    end
    self.setropeframe:setPosition(pos.x - localPos.x + offset.x, pos.y - localPos.y + offset.y)
  end
end

function vehicleActionerMainView:AngleBarOnValueChanged_UI(value, info)
  local bar_left = self.widgets.setAngleSlider:getChild("bar_left")
  local bar_right = self.widgets.setAngleSlider:getChild("bar_right")
  local width = 180
  local barWidth = 0
  if info.id == BLOCK_MECHA_ROTATE or info.id == BLOCK_REVOLUTE_JOINT then
    barWidth = math.abs(value) / self.define.angleSliderCmd_360.max * width
  elseif info.id == BLOCK_JOINT_T_REVOLUTE then
    barWidth = math.abs(value) / self.define.angleSliderCmd_90.max * width
  end
  self.anglesliderval:setText(tostring(value) .. "\194\176")
  if value < 0 then
    bar_left:setVisible(true)
    bar_right:setVisible(false)
    bar_left:setWidth(barWidth)
  elseif 0 < value then
    bar_left:setVisible(false)
    bar_right:setVisible(true)
    bar_right:setWidth(barWidth)
  else
    bar_left:setVisible(false)
    bar_right:setVisible(false)
    bar_left:setWidth(0)
    bar_right:setWidth(0)
  end
end

function vehicleActionerMainView:RopeBarOnValeChanged_UI(value, curBtnInfo)
  self.ropeVal:setText(tostring(value))
end

function vehicleActionerMainView:InitListViewFrame()
  local count = self.define.MAX_LINE_NUM
  local list = self.mainbox
  GetInst("MiniUIComponents"):clearCallback(list, "GList.itemRenderer")
  GetInst("MiniUIComponents"):setCallback(list, "GList.itemRenderer", function(comp, idx, obj)
    idx = idx + 1
    local cell = tolua.cast(obj, "miniui.GButton")
    cell:setCustomData({
      idx = tonumber(idx)
    })
    self:UpdatePartCellInfo(idx, self.model:GetByKey("DataStruct"), cell, self.model:GetByKey("BanMap"))
  end)
  list:setVirtual()
  list:setNumItems(count)
end

function vehicleActionerMainView:AddIndexBtnEvent(indexBtn, index, cell)
  if indexBtn.bindKey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(indexBtn, indexBtn.bindKey)
  end
  indexBtn.bindKey = GetInst("MiniUIEventDispatcher"):addEventListener(indexBtn, UIEventType_Click, function(obj, context)
    local ctrl = GetInst("MiniUIManager"):GetCtrl("vehicleActionerMain")
    if ctrl and ctrl.ActiveLineBtnClicked then
      ctrl:ActiveLineBtnClicked(index, cell)
    end
  end)
end

function vehicleActionerMainView:AddColumnBtnEvent(columnBtn, index, column, cell)
  if columnBtn.bindKey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(columnBtn, columnBtn.bindKey)
  end
  columnBtn.bindKey = GetInst("MiniUIEventDispatcher"):addEventListener(columnBtn, UIEventType_Click, function(obj, context)
    local ctrl = GetInst("MiniUIManager"):GetCtrl("vehicleActionerMain")
    if ctrl and ctrl.ActiveLineBtnClicked then
      ctrl:UnitBtnClicked(obj, index, column, cell)
    end
  end)
end

function vehicleActionerMainView:UpdatePartCellInfo(index, rowsdata, cell, banmap)
  if not cell then
    return
  end
  if banmap[index] == nil then
  end
  local isBan = self.define.BanState.Baned == banmap[index] and true or false
  local compType = {
    comp_joint_t_revolute = 0,
    comp_joint_arm_prismatic = 1,
    comp_mecha_slider = 2,
    comp_mecha_rotate = 3
  }
  local indexBtn = cell:getChildByPath("comp_index.btn_indexBtnActive")
  local numtext = indexBtn:getChild("lbl_indexNum")
  local indexBkg = indexBtn:getChild("ld_indexBkg")
  numtext:setText(tostring(index))
  if isBan then
    indexBkg:setURL("ui://vehicleActioner/image/btn_instruct_num_d")
  else
    indexBkg:setURL("ui://vehicleActioner/image/btn_instruct_num")
  end
  self:AddIndexBtnEvent(indexBtn, index, cell)
  for i = 1, self.define.MAX_COLUMN_NUM do
    local comp_unit = cell:getChildByPath("comp_unit" .. i)
    local onebtn = comp_unit:getChild("btn_unit")
    self:AddColumnBtnEvent(onebtn, index, i, cell)
    local onerow = rowsdata[i]
    if onerow ~= nil then
      comp_unit:setVisible(true)
      local control = onebtn:getController("c1")
      local angletext = comp_unit:getChild("lbl_text")
      if onerow.id == BLOCK_MECHA_SLIDER or onerow.id == BLOCK_PRISMATIC_JOINT then
        control:setSelectedIndex(compType.comp_mecha_slider)
        local icon = onebtn:getChildByPath("comp_mecha_slider.ld_icon")
        angletext:setVisible(false)
        if onerow.val[index] == 0 then
          icon:setURL("ui://vehicleActioner/image/btn_instruct_n")
        elseif onerow.val[index] == 1 then
          icon:setURL("ui://vehicleActioner/image/btn_instruct_h")
        end
        if isBan then
          icon:setGrayed(true)
        else
          icon:setGrayed(false)
        end
      elseif onerow.id == BLOCK_MECHA_ROTATE or onerow.id == BLOCK_REVOLUTE_JOINT then
        control:setSelectedIndex(compType.comp_mecha_rotate)
        local angle = onebtn:getChildByPath("comp_mecha_rotate.ld_angle")
        local angle_reverse = onebtn:getChildByPath("comp_mecha_rotate.ld_angle_reverse")
        local arrow = onebtn:getChildByPath("comp_mecha_rotate.ld_arrow")
        local rotateicon = onebtn:getChildByPath("comp_mecha_rotate.ld_rotate")
        angletext:setVisible(true)
        angletext:setText(onerow.val[index] .. "\194\176")
        local value = onerow.val[index] / 360
        if 0 < value then
          angle:setVisible(true)
          angle_reverse:setVisible(false)
          angle:setFillAmount(value)
          arrow:setScaleX(1)
        elseif value < 0 then
          angle:setVisible(false)
          angle_reverse:setVisible(true)
          angle_reverse:setFillAmount(math.abs(onerow.val[index]) / 360)
          angle_reverse:setScaleX(-1)
          arrow:setScaleX(-1)
        else
          angle:setVisible(false)
          angle_reverse:setVisible(false)
        end
        if onerow.val[index] == 0 then
          arrow:setVisible(false)
        else
          arrow:setVisible(true)
        end
        if isBan then
          rotateicon:setGrayed(true)
          angle:setVisible(false)
          angle_reverse:setVisible(false)
          angletext:setAlpha(0.3)
        else
          rotateicon:setGrayed(false)
          angletext:setAlpha(1)
        end
      elseif onerow.id == BLOCK_JOINT_ARM_PRISMATIC then
        control:setSelectedIndex(compType.comp_joint_arm_prismatic)
        local angle = onebtn:getChildByPath("comp_joint_arm_prismatic.ld_angle")
        local RopeText = onebtn:getChildByPath("comp_joint_arm_prismatic.lbl_ropeText")
        local rotateicon = onebtn:getChildByPath("comp_joint_arm_prismatic.ld_rotate")
        angletext:setVisible(false)
        RopeText:setText(onerow.val[index])
        local value = onerow.val[index] / 15
        if 0 < value then
          angle:setVisible(true)
          angle:setSize(50 * value, 32)
        else
          angle:setVisible(false)
        end
        if isBan then
          rotateicon:setGrayed(true)
          angle:setGrayed(true)
        else
          rotateicon:setGrayed(false)
          angle:setGrayed(false)
        end
      elseif onerow.id == BLOCK_JOINT_T_REVOLUTE then
        control:setSelectedIndex(compType.comp_joint_t_revolute)
        local angle = onebtn:getChildByPath("comp_joint_t_revolute.ld_angle")
        local angle_reverse = onebtn:getChildByPath("comp_joint_t_revolute.ld_angle_reverse")
        local arrow = onebtn:getChildByPath("comp_joint_t_revolute.ld_arrow")
        local rotateicon = onebtn:getChildByPath("comp_joint_t_revolute.ld_rotate")
        angletext:setText(onerow.val[index] .. "\194\176")
        local value = onerow.val[index] / 360
        if 0 < value then
          angle:setVisible(true)
          angle_reverse:setVisible(false)
          angle:setFillAmount(value)
          arrow:setScaleX(1)
        elseif value < 0 then
          angle:setVisible(false)
          angle_reverse:setVisible(true)
          angle_reverse:setFillAmount(math.abs(onerow.val[index]) / 360)
          angle_reverse:setScaleX(-1)
          arrow:setScaleX(-1)
        else
          angle:setVisible(false)
          angle_reverse:setVisible(false)
        end
        if onerow.val[index] == 0 then
          arrow:setVisible(false)
        else
          arrow:setVisible(true)
        end
        if isBan then
          rotateicon:setGrayed(true)
          angle:setVisible(false)
          angle_reverse:setVisible(false)
          angletext:setAlpha(0.3)
        else
          rotateicon:setGrayed(false)
          angletext:setAlpha(1)
        end
      end
    else
      comp_unit:setVisible(false)
    end
  end
end

function vehicleActionerMainView:findCell(index)
  local items = self.mainbox:getChildren()
  for i, v in ipairs(items or {}) do
    local cell = tolua.cast(v, "miniui.GButton")
    local customData = cell:getCustomData()
    if customData.idx == index then
      return cell
    end
  end
  return nil
end

return vehicleActionerMainView
