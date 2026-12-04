local MotionVerifyView = Class("MotionVerifyView", ClassList.UIBaseView)

function MotionVerifyView:Create(param)
  return ClassList.MotionVerifyView.new(param)
end

function MotionVerifyView:Init(param)
  self.deleteBtn = getglobal("MotionVerifyOperationFrameDeleteBtn")
  self.selectBtn = getglobal("MotionVerifyOperationFrameAllSelectBtn")
  self.selectBtnList = getglobal("MotionVerifyOperationFrameSelectBtnList")
  self.selectBtnListBkg = getglobal("MotionVerifyOperationFrameSelectBtnListBkg")
  self.selectBtnTitleDown = getglobal("MotionVerifyOperationFrameSelectBtnTitleDown")
  self.selectBtnTitleName = getglobal("MotionVerifyOperationFrameSelectBtnTitleName")
  self.DetailFrame = getglobal("MotionVerifyDetailFrame")
  self.DetailFrameSubIndex = getglobal("MotionVerifyDetailFrameSubIndex")
  self.DetailFrameSubIndexFoldIcon = getglobal("MotionVerifyDetailFrameSubIndexFoldIcon")
  self.DetailFrameSubIndexList = getglobal("MotionVerifyDetailFrameSubIndexIndexList")
  self.ModelView = getglobal("MotionVerifyDetailFrameModelView")
  self.listView = getglobal("MotionVerifyOperationFrameActionListView")
  self.banBtn = getglobal("MotionVerifyDetailFrameBanBtn")
  self.informFrame = getglobal("MotionVerifyInformFrame")
  self.informFrameContextEdit = getglobal("MotionVerifyInformFrameContextEdit")
  self:ViewLayout()
  self.SelectReasonTickIndex = 0
end

function MotionVerifyView:ViewLayout()
  self.DetailFrameSubIndex = self:GetChild("SubIndex", self.DetailFrame)
  self.DetailFrameSubIndexTitle = self:GetChild("Title", self.DetailFrameSubIndex)
  self.DetailFrameSubIndexFold = self:GetChild("Fold", self.DetailFrameSubIndex)
  self.DetailFrameSubIndexList = self:GetChild("IndexList", self.DetailFrameSubIndex)
  self.DetailFrameSubIndexListPlane = self:GetChild("Plane", self.DetailFrameSubIndexList)
  self.DetailFrameSubIndexListTab = {}
  self.maxSubIndexTab = 20
  for i = 1, self.maxSubIndexTab do
    self.DetailFrameSubIndexListTab[i] = self:GetChild("Tab" .. i, self.DetailFrameSubIndexList)
    local offsetX, offsetY = 15 + (i - 1) % 5 * 60, math.floor((i - 1) / 5) * 60
    self.DetailFrameSubIndexListTab[i]:SetPoint("topleft", self.DetailFrameSubIndexListPlane:GetName(), "topleft", offsetX, offsetY)
    if self.define.group_animation_child_type[i] then
      local motionConfig = self.define.single_animation_cfg[self.define.group_animation_child_type[i]]
      if motionConfig and motionConfig.icon then
        self:GetChild("Icon", self.DetailFrameSubIndexListTab[i]):SetTexUV(motionConfig.icon)
      elseif motionConfig and motionConfig.iconPath then
        self:GetChild("Icon", self.DetailFrameSubIndexListTab[i]):SetTexture(motionConfig.iconPath, true)
      end
    end
  end
  self.DetailFrameDescList = self:GetChild("DescList", self.DetailFrame)
  self.DetailFrameDescListPlane = self:GetChild("Plane", self.DetailFrameDescList)
  self.DetailFrameDescListContent = {}
  self.maxDescContent = 10
  for i = 1, self.maxDescContent do
    self.DetailFrameDescListContent[i] = self:GetChild("Content" .. i, self.DetailFrameDescList)
    self.DetailFrameDescListContent[i]:SetPoint("top", self.DetailFrameDescListPlane:GetName(), "top", 0, (i - 1) * 40)
  end
end

function MotionVerifyView:UpdateModelView()
  self:DetachModelActor()
  local modelActorBody = UIActorBodyManager:getAvatarBody(97, false)
  if modelActorBody then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      self.ModelView:attachActorBody(modelActorBody, 0, false)
    else
      modelActorBody:attachUIModelView(self.ModelView, 0, false)
    end
  end
end

function MotionVerifyView:DetachModelActor()
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    self.ModelView:detachActorBody()
  else
  end
end

function MotionVerifyView:PlayAnimation(motionData)
  local actorBody = UIActorBodyManager:getAvatarBody(97, false)
  if motionData and actorBody then
    ARMotionCapture:PlayCustomAnim(actorBody, motionData.MotionID, true, motionData.From)
  elseif actorBody then
    actorBody:stopAllAnim()
  end
end

function MotionVerifyView:FoldAnimationIndex()
  self.DetailFrameSubIndexFoldState = true
  self.DetailFrameSubIndex:SetHeight(50)
  self.DetailFrameSubIndexFoldIcon:SetAngle(180)
  self.DetailFrameSubIndexList:Hide()
end

function MotionVerifyView:UnfoldAnimationIndex()
  self.DetailFrameSubIndexFoldState = false
  self.DetailFrameSubIndexFoldIcon:SetAngle(0)
  local offsetY = 60 * math.ceil(#self.define.group_animation_child_type / 5)
  self.DetailFrameSubIndex:SetHeight(50 + math.min(offsetY, 113))
  self.DetailFrameSubIndexList:Show()
  self.DetailFrameSubIndexList:SetHeight(math.min(offsetY, 113))
  self.DetailFrameSubIndexListPlane:SetHeight(offsetY)
end

function MotionVerifyView:UpdateDetailDesc(motionData)
  if not motionData then
    self:UpdateDetailDescList({})
    return
  end
  local descContents = {}
  table.insert(descContents, {
    GetS(20405),
    "\229\138\168\228\189\156"
  })
  table.insert(descContents, {
    GetS(20407),
    tostring(motionData.AuthUin)
  })
  table.insert(descContents, {
    "\229\138\168\228\189\156ID",
    motionData.MotionID
  })
  local fileSize = 0
  if not motionData.DataType or motionData.DataType == MotionDataType.SINGLE then
    local motionConfig = self.define.single_animation_cfg[motionData.MotionType]
    if motionConfig then
      table.insert(descContents, {
        GetS(20404),
        motionData.Name
      })
      table.insert(descContents, {
        GetS(20406),
        GetS(motionConfig.nameID)
      })
      fileSize = motionData.FileSize or 0
    end
  elseif motionData.DataType == MotionDataType.GROUP then
    for _, value in pairs(motionData.Motion) do
      local motionConfig = self.define.single_animation_cfg[value.MotionType]
      if motionConfig then
        fileSize = (value.FileSize or 0) + fileSize
      end
    end
  end
  table.insert(descContents, {
    GetS(20408),
    self:bytesToSpace(fileSize)
  })
  self:UpdateDetailDescList(descContents)
end

function MotionVerifyView:UpdateDetailDescList(contents)
  local ncount = #contents
  for i = 1, self.maxDescContent do
    if i <= ncount then
      self.DetailFrameDescListContent[i]:Show()
      local content = contents[i]
      self:GetChild("Title", self.DetailFrameDescListContent[i]):SetText(content[1])
      self:GetChild("Content", self.DetailFrameDescListContent[i]):SetText(content[2])
    else
      self.DetailFrameDescListContent[i]:Hide()
    end
  end
  local height = math.max(250, ncount * 40)
  self.DetailFrameDescListPlane:SetHeight(height)
end

function MotionVerifyView:UpdateDetailView(data)
  self:PlayAnimation(data)
  self:UpdateDetailDesc(data)
end

function MotionVerifyView:UpdateAnimationItem(motionData)
  if motionData and motionData.DataType == MotionDataType.GROUP then
    self.DetailFrameSubIndex:Show()
  else
    self.DetailFrameSubIndex:Hide()
    return
  end
  for i = 1, self.maxSubIndexTab do
    if i <= #self.define.group_animation_child_type and motionData then
      self.DetailFrameSubIndexListTab[i]:Show()
      local curType = self.define.group_animation_child_type[i]
      local motionConfig = self.define.single_animation_cfg[curType]
      local listTabIcon = self:GetChild("Icon", self.DetailFrameSubIndexListTab[i])
      if motionConfig.icon then
        listTabIcon:SetTexUV(motionConfig.icon)
      elseif motionConfig.iconPath then
        listTabIcon:SetTexture(motionConfig.iconPath, true)
      end
      if motionData and motionData.DataType == MotionDataType.GROUP then
        if motionData.Motion[curType] then
          listTabIcon:SetBlendAlpha(1)
        else
          listTabIcon:SetBlendAlpha(0.5)
        end
      end
    else
      self.DetailFrameSubIndexListTab[i]:Hide()
    end
  end
end

function MotionVerifyView:UpdateSelectView(def, disauto)
  if self.deleteBtn:IsShown() and not disauto then
    self.deleteBtn:Hide()
    self.selectBtn:Hide()
    self.selectBtnList:Show()
    self.selectBtnListBkg:Show()
    self.selectBtnTitleDown:SetAngle(180)
  else
    self.deleteBtn:Show()
    self.selectBtn:Show()
    self.selectBtnTitleDown:SetAngle(0)
    self.selectBtnList:Hide()
    self.selectBtnListBkg:Hide()
    if def and def.name then
      self.selectBtnTitleName:SetText(def.name)
    end
  end
end

function MotionVerifyView:RefreshListView(isStatic)
  local isStatic = isStatic or false
  local width = self.listView:GetRealWidth2()
  local height = self.listView:GetRealHeight2()
  self.listView:initData(width, height, 8, 8, isStatic)
end

function MotionVerifyView:UpdateCellView(cell, data)
  if not data then
    return
  end
  self:HideAllCellUI(cell)
  local ui_Icon = self:GetChild("Icon", cell)
  local ui_Check = self:GetChild("Check", cell)
  local ui_Tips = self:GetChild("Tips", cell)
  ui_Icon:SetTextureHuiresXml("ui/mobile/texture2/shop.xml")
  ui_Icon:SetTexUV("icon_model")
  if data.ui_Check then
    ui_Check:Show()
  end
  if type(data.check_state) == "number" and data.check_state >= MotionAudit_Status.ACT_CHECK_STATE.REVIEWED then
    ui_Tips:SetText("\229\183\178\229\174\161\230\160\184")
  else
    ui_Tips:SetText("\230\156\170\229\174\161\230\160\184")
  end
  self:UpdaItemSelectView(cell, data)
end

function MotionVerifyView:UpdaItemSelectView(cell, data)
  if data then
    local ui_SelectBtn = self:GetChild("Select", cell)
    local ui_Tick = self:GetChild("Tick", ui_SelectBtn)
    if data.ui_Select then
      ui_SelectBtn:Show()
    end
    if data.ui_SelectTick then
      ui_Tick:Show()
    else
      ui_Tick:Hide()
    end
  end
end

function MotionVerifyView:HideAllCellUI(cell)
  local ui_SelectBtn = self:GetChild("Select", cell)
  local ui_Check = self:GetChild("Check", cell)
  ui_SelectBtn:Hide()
  ui_Check:Hide()
end

function MotionVerifyView:bytesToSpace(bitSize)
  local k_n = bitSize / 1024
  local m_n = k_n / 1024
  local g_n = m_n / 1024
  if 1 <= g_n then
    return string.format("%dGB", math.ceil(g_n))
  elseif 1 <= m_n then
    return string.format("%dMB", math.ceil(m_n))
  else
    return string.format("%dKB", math.ceil(k_n))
  end
end

function MotionVerifyView:OpenSelectReasonView()
  local thread_event = "SelectCostType"
  
  local function Onclose(ret)
    if ret and ret.type == "Submit" then
      threadpool:notify(thread_event, ErrorCode.OK, ret)
    end
    threadpool:notify(thread_event, ErrorCode.FAILED, ret)
  end
  
  local param = {close_Callback = Onclose}
  self:SelectReasonView(param)
  local code, ret = threadpool:wait(thread_event, 10000000)
  print(code, ret)
  return code, ret
end

function MotionVerifyView:SelectReasonView(param)
  self.SelectReasonViewCallBack = param.close_Callback
  for i = 1, 9 do
    local tickedBtn = self:GetChild("TickedBtn" .. i, self.informFrame)
    local tick = self:GetChild("Tick", tickedBtn)
    local name = self:GetChild("Name", tickedBtn)
    if self.define.reasonViewDef[i] then
      name:SetText(self.define.reasonViewDef[i].name)
      tickedBtn:Show()
    else
      tickedBtn:Hide()
    end
    tick:Hide()
  end
  self.informFrame:Show()
end

function MotionVerifyView:CloseSelectReasonView(ret)
  if self.SelectReasonViewCallBack then
    ret = ret or {}
    local text = self.informFrameContextEdit:GetText()
    ret.text = text
    ret.index = self.SelectReasonTickIndex
    if text == "" or ret.index == 0 then
      ShowGameTipsWithoutFilter("\232\190\147\229\133\165\228\191\161\230\129\175\228\184\141\229\174\140\229\133\168")
      return
    end
    self.SelectReasonViewCallBack(ret)
  end
  self:SelectReasonTick(0)
  self.informFrameContextEdit:SetText("")
  self.informFrame:Hide()
end

function MotionVerifyView:SelectReasonTick(index)
  local tick = self:GetChild("TickedBtn" .. index .. "Tick", self.informFrame)
  if tick then
    tick:Show()
  end
  if index ~= self.SelectReasonTickIndex and self.SelectReasonTickIndex > 0 then
    tick = self:GetChild("TickedBtn" .. self.SelectReasonTickIndex .. "Tick", self.informFrame)
    if tick then
      tick:Hide()
    end
  end
  self.SelectReasonTickIndex = index
end
