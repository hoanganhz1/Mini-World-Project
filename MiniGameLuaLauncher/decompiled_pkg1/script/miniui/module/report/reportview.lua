local ReportView = Class("ReportView", ClassList.UIBaseView)

function ReportView:Create(param)
  return ClassList.ReportView.new(param)
end

function ReportView:Init(param)
  self.super:Init(param)
end

function ReportView:RefreshFrameLevel()
  self.root:SetFrameStrata(FS_HIGH)
  self.root:SetFrameLevel(6500)
end

function ReportView:InitView()
  self:RefreshFrameLevel()
  self.root:getChildByPath("top_title.title"):setText(GetS(10535))
  self.normalCheckList = self.root:getChildByPath("normal_check.list")
  self.playercenterCheckList = self.root:getChildByPath("playercenter_check.list")
  self.voiceCheckList = self.root:getChildByPath("voice_check.list")
  self.mapDetailTypeSelCheckList = self.root:getChildByPath("map_detail_type_sel_check.list")
  self.mapDetailAberrantBehaviorTypeSelCheckList = self.root:getChildByPath("map_detail_aberrant_behavior_sel_check.list")
  self.mapDetailMapContentTypeSelCheckList = self.root:getChildByPath("map_detail_map_content_sel_check.list")
  self.mapDetailAberrantBehaviorSelNode = self.root:getChildByPath("map_detail_aberrant_behavior_sel_node")
  self.mapDetailMapContentSelNode = self.root:getChildByPath("map_detail_map_content_sel_node")
  self.mapDetailInputIdNode = self.root:getChildByPath("map_detail_input_id_node")
  self.mapDetailImgUploadNode = self.root:getChildByPath("map_detail_img_upload_node")
  self.mapDetailMaxImgUploadCount = 3
  self.mapDetailSelImgPathTbl = {}
  self.mapDetailGetMapIdTipNode = self.root:getChildByPath("map_detail_get_map_id_node")
  self:RefreshUIStatus()
end

function ReportView:GetSelId(list)
  local items = list:getChildren()
  for i, v in ipairs(items or {}) do
    local check = tolua.cast(v, "miniui.GButton")
    if check:isSelected() then
      return i
    end
  end
  return 0
end

function ReportView:GetSelStringId(list)
  local items = list:getChildren()
  for i, v in ipairs(items or {}) do
    local check = tolua.cast(v, "miniui.GButton")
    if check:isSelected() then
      return v.stringId
    end
  end
  return 0
end

function ReportView:ResetNotSelectedCheck(typeTbl, list, curSelCheck)
  local items = list:getChildren()
  for i, v in ipairs(items or {}) do
    local check = tolua.cast(v, "miniui.GButton")
    check:setSelected(curSelCheck == i)
  end
end

function ReportView:ResetAllCheck(typeTbl, list, default, callback, font)
  local count = typeTbl.count
  local stringIdTbl = typeTbl.stringIdTbl
  default = default or 1
  if not list.bSetItemRenderCallback then
    list.bSetItemRenderCallback = true
    GetInst("MiniUIComponents"):setCallback(list, "GList.itemRenderer", function(comp, idx, obj)
      idx = idx + 1
      local check = tolua.cast(obj, "miniui.GButton")
      local stringId = stringIdTbl[idx]
      check:setText(GetS(stringId))
      check:setSelected(idx == default)
      obj.stringId = stringId
      if font then
        check:setTitleFontSize(font)
      end
      if check.bindKey then
        GetInst("MiniUIEventDispatcher"):removeEventListener(check, check.bindKey)
      end
      check.bindKey = GetInst("MiniUIEventDispatcher"):addEventListener(check, UIEventType_Click, function(obj, context)
        self:ResetNotSelectedCheck(typeTbl, list, idx)
        if callback then
          callback(check, idx)
        end
      end)
    end)
  end
  list:setNumItems(count)
end

function ReportView:RefreshNormalCheckBtn()
  self:ResetAllCheck(GetInst("ReportManager"):GetNormalSubSelTypeTbl(), self.normalCheckList, 0)
end

function ReportView:RefreshPlayerCenterFirstStepCheckBtn()
  self:ResetAllCheck(GetInst("ReportManager"):GetPlayerCenterSubSelTypeTbl(), self.playercenterCheckList)
end

function ReportView:RefreshRoomVoiceCheckBtn()
  local typeTbl = GetInst("ReportManager"):GetRoomVoiceSubSelTypeTbl()
  self:ResetAllCheck(typeTbl, self.voiceCheckList, nil, function(check, index)
    if index == GetInst("ReportManager"):GetRoomVoiceSubSelTypeTbl().player_voice then
      local data = GetInst("ReportManager"):GetReportData()
      if InformFrameCheckViceInformPlayer(data.op_uin) then
        ShowGameTips(GetS(10537), 3)
        self:ResetNotSelectedCheck(typeTbl, self.voiceCheckList, GetInst("ReportManager"):GetRoomVoiceSubSelTypeTbl().player)
      end
    end
  end)
end

function ReportView:RefreshMapDetailTypeSelCheckBtn()
  self.mapDetailAberrantBehaviorSelNode:setVisible(false)
  self.mapDetailMapContentSelNode:setVisible(false)
  self.mapDetailInputIdNode:setVisible(false)
  self.mapDetailImgUploadNode:setVisible(false)
  self.bInitAberrantBehavior = false
  self.bInitMapContent = false
  self:ResetAllCheck(GetInst("ReportManager"):GetMapDetailSubSelTypeTbl(), self.mapDetailTypeSelCheckList, 0, function(check, index)
    self.mapDetailInputIdNode:setVisible(false)
    self.mapDetailImgUploadNode:setVisible(false)
    if index == GetInst("ReportManager"):GetMapDetailSubSelTypeTbl().aberrant_behavior then
      self.mapDetailAberrantBehaviorSelNode:setVisible(true)
      self.mapDetailMapContentSelNode:setVisible(false)
      if not self.bInitAberrantBehavior then
        self.bInitAberrantBehavior = true
        self:RefreshMapDetailAberrantBehaviorTypeSelCheckBtn()
      end
    elseif index == GetInst("ReportManager"):GetMapDetailSubSelTypeTbl().map_content then
      self.mapDetailAberrantBehaviorSelNode:setVisible(false)
      self.mapDetailMapContentSelNode:setVisible(true)
      if self:GetSelId(self.mapDetailMapContentTypeSelCheckList) == GetInst("ReportManager"):GetMapDetailMapContentSubSelTypeTbl().map_copy then
        self.mapDetailInputIdNode:setVisible(true)
        self.mapDetailImgUploadNode:setVisible(true)
      end
      if not self.bInitMapContent then
        self.bInitMapContent = true
        self:RefreshMapDetailMapContentTypeSelCheckBtn()
        self:RefreshMapDetailInputNode()
        self:RefreshMapDetailImgUploadNode()
      end
    end
    self:RefreshUIStatus()
  end, 24)
end

function ReportView:RefreshMapDetailAberrantBehaviorTypeSelCheckBtn()
  self.mapDetailAberrantBehaviorTypeSelCheckList:setColumnCount(4)
  self.mapDetailAberrantBehaviorTypeSelCheckList:setColumnGap(200)
  self:ResetAllCheck(GetInst("ReportManager"):GetMapDetailAberrantBehaviorSubSelTypeTbl(), self.mapDetailAberrantBehaviorTypeSelCheckList, 0, function(check, index)
    self:RefreshUIStatus()
  end, 24)
end

function ReportView:RefreshMapDetailMapContentTypeSelCheckBtn()
  self.mapDetailMapContentTypeSelCheckList:setColumnCount(4)
  self.mapDetailMapContentTypeSelCheckList:setColumnGap(165)
  self.mapDetailMapContentTypeSelCheckList:setLineGap(6)
  self:ResetAllCheck(GetInst("ReportManager"):GetMapDetailMapContentSubSelTypeTbl(), self.mapDetailMapContentTypeSelCheckList, 0, function(check, index)
    if index == GetInst("ReportManager"):GetMapDetailMapContentSubSelTypeTbl().map_copy then
      self.mapDetailInputIdNode:setVisible(true)
      self.mapDetailImgUploadNode:setVisible(true)
    else
      self.mapDetailInputIdNode:setVisible(false)
      self.mapDetailImgUploadNode:setVisible(false)
    end
    self:RefreshUIStatus()
  end, 24)
end

function ReportView:RefreshMapDetailInputNode()
  local input = self.root:getChildByPath("map_detail_input_id")
  if input.bindKey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(input, input.bindKey)
  end
  input.bindKey = GetInst("MiniUIEventDispatcher"):addEventListener(input, UIEventType_LostFocus, function(obj, context)
    input:setText(tonumber(input:getText()))
    local mapid = input:getText()
    if mapid == "" then
      self:RefreshUIStatus()
      return
    end
    threadpool:work(function()
      ReqMapInfo({mapid}, function(maps)
        if not GetInst("MiniUIManager"):IsShown("Report") then
          return
        end
        if maps and 0 < #maps then
          input:setText(mapid)
        else
          ShowGameTipsWithoutFilter(GetS(192024))
          input:setText("")
        end
        self:RefreshUIStatus()
      end)
    end)
  end)
  input:setText("")
  input:setPrompt("[color=#FFB9B9B9]" .. GetS(192005) .. "[/color]")
end

function ReportView:GetMapDetailSelImgPathTbl()
  return self.mapDetailSelImgPathTbl or {}
end

function ReportView:RefreshMapDetailImgUploadItem()
  local items = self.mapDetailImgUploadNode:getChild("list"):getChildren()
  for index, obj in ipairs(items or {}) do
    local item = tolua.cast(obj, "miniui.GButton")
    local pic = item:getChild("pic")
    local selPhotoBtn = item:getChild("btn_selphoto")
    if selPhotoBtn.bindKey then
      GetInst("MiniUIEventDispatcher"):removeEventListener(selPhotoBtn, selPhotoBtn.bindKey)
    end
    selPhotoBtn.bindKey = GetInst("MiniUIEventDispatcher"):addEventListener(selPhotoBtn, UIEventType_Click, function(obj, context)
      if GetClientInfo():isPC() then
        self.root:setTouchable(false)
        getglobal("MaskFrame"):Show()
      end
      self:AddCoverPicture(index, function(picUrl)
        if picUrl then
          pic:setForceIcon(picUrl)
          self.mapDetailSelImgPathTbl[index] = picUrl
          self:RefreshMapDetailImgUploadItem()
        end
        self.root:setTouchable(true)
        getglobal("MaskFrame"):Hide()
      end)
    end)
    local deleteBtn = item:getChild("btn_delete")
    if deleteBtn.bindKey then
      GetInst("MiniUIEventDispatcher"):removeEventListener(deleteBtn, deleteBtn.bindKey)
    end
    deleteBtn.bindKey = GetInst("MiniUIEventDispatcher"):addEventListener(deleteBtn, UIEventType_Click, function(obj, context)
      pic:setForceIcon("")
      self.mapDetailSelImgPathTbl[index] = nil
      self:RefreshMapDetailImgUploadItem()
    end)
    local imgPathCount = table.num_pairs(self.mapDetailSelImgPathTbl)
    if self.mapDetailSelImgPathTbl[index] then
      selPhotoBtn:setVisible(false)
      if imgPathCount == index then
        deleteBtn:setVisible(true)
      else
        deleteBtn:setVisible(false)
      end
    else
      selPhotoBtn:setVisible(true)
      deleteBtn:setVisible(false)
    end
    item:setVisible(index <= imgPathCount + 1)
  end
end

function ReportView:RefreshMapDetailImgUploadNode()
  local list = self.mapDetailImgUploadNode:getChild("list")
  list:setNumItems(self.mapDetailMaxImgUploadCount)
  self:RefreshMapDetailImgUploadItem()
end

function ReportView:AddCoverPicture(index, success_callback)
  print("ReportView:AddCoverPicture:")
  local temppic = g_photo_root .. "Report_temp.png"
  local temppicname = g_photo_root .. "Report_temp1.png"
  local picname = g_photo_root .. "Report" .. index .. ".png"
  local pictype
  if gFunc_isStdioFileExist(picname) then
    gFunc_deleteStdioFile(picname)
  end
  SandboxLua.eventDispatcher:CreateEvent(nil, "ON_IMAGE_PICKED")
  if self.reportHandler then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "ON_IMAGE_PICKED", self.reportHandler)
    self.reportHandler = nil
  end
  self.reportHandler = SandboxLua.eventDispatcher:SubscribeEvent(nil, "ON_IMAGE_PICKED", function(context)
    local ui = GetInst("MiniUIManager"):GetCtrl("Report")
    if not ui or not ui.view then
      return
    end
    local self = ui.view
    if self.reportHandler then
      SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "ON_IMAGE_PICKED", self.reportHandler)
      self.reportHandler = nil
    end
    local picSize = gFunc_getStdioFileSize(temppic)
    picSize = picSize / 1024
    local width, height = 512, 288
    local tipstring = GetS(25764) .. "\n" .. tostring(width) .. "*" .. tostring(height) .. " < " .. GetS(25754) .. " < " .. tostring(2048) .. "*" .. tostring(2048) .. [[

 ]] .. GetS(25755) .. " < " .. tostring(5) .. "M"
    if 5120 <= picSize then
      MessageBox(4, tipstring)
      success_callback()
      return
    end
    local ret = Snapshot:cutPicMaxSize(temppic, temppicname, width, height)
    if 0 == ret then
      gFunc_renameStdioPath(temppicname, picname)
    elseif 3 == ret then
      MessageBox(4, tipstring)
      success_callback()
      return
    end
    if gFunc_isStdioFileExist(picname) then
      success_callback(picname)
    else
      success_callback(nil)
    end
  end)
  if GetClientInfo():isPC() then
    pictype = GetClientInfo():showImagePicker(temppic, 1, true)
  else
    pictype = GetClientInfo():showImagePicker(temppic, 1, false)
  end
  if pictype == 0 then
    success_callback(nil)
  end
end

function ReportView:SetMapDetailGetMapIdTipVisible(bl)
  self.mapDetailGetMapIdTipNode:setVisible(bl)
end

function ReportView:setSendBtnEnable(bl)
  self.widgets.btn_ok:setGrayed(not bl)
  self.widgets.btn_ok:setTouchable(bl)
end

function ReportView:RefreshUIStatus()
  local input_report = self.root:getChildByPath("input_report")
  input_report:setPrompt("[color=#96A19D]" .. GetS(10555) .. " " .. "[/color]")
  if input_report.bindKey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(input_report, input_report.bindKey)
  end
  local minInput, maxInput = 6, 100
  input_report.bindKey = GetInst("MiniUIEventDispatcher"):addEventListener(input_report, UIEventType_LostFocus, function(obj, context)
    local content = GetStringByLength(input_report:getText(), maxInput)
    input_report:setText(content)
    self:RefreshUIStatus()
  end)
  if GetInst("ReportManager"):GetCurTidType() == GetInst("ReportManager"):GetTidTypeTbl().map_detail then
    self.widgets.btn_ok:setText(GetS(4742))
    if self:GetSelId(self.mapDetailTypeSelCheckList) == GetInst("ReportManager"):GetMapDetailSubSelTypeTbl().aberrant_behavior then
      if self:GetSelId(self.mapDetailAberrantBehaviorTypeSelCheckList) == 0 then
        self:setSendBtnEnable(false)
      else
        self:setSendBtnEnable(true)
      end
    elseif self:GetSelId(self.mapDetailTypeSelCheckList) == GetInst("ReportManager"):GetMapDetailSubSelTypeTbl().map_content then
      if self:GetSelId(self.mapDetailMapContentTypeSelCheckList) == 0 then
        self:setSendBtnEnable(false)
      elseif self:GetSelId(self.mapDetailMapContentTypeSelCheckList) == GetInst("ReportManager"):GetMapDetailMapContentSubSelTypeTbl().map_copy then
        input_report:setPrompt("[color=#96A19D]" .. GetS(192007) .. " " .. "[/color]")
        local input = self.root:getChildByPath("map_detail_input_id")
        if input:getText() ~= "" then
          self:setSendBtnEnable(true)
        else
          self:setSendBtnEnable(false)
        end
      else
        self:setSendBtnEnable(true)
      end
    else
      self:setSendBtnEnable(false)
    end
    local content, length = GetStringByLength(input_report:getText(), maxInput)
    if minInput > length or maxInput < length then
      self:setSendBtnEnable(false)
    end
  else
    self.widgets.btn_ok:setText(GetS(3694))
    self:setSendBtnEnable(true)
  end
end

return ReportView
