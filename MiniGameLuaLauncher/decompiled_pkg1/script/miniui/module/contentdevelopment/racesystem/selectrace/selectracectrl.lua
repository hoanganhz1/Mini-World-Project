local SelectRaceCtrl = Class("SelectRaceCtrl", ClassList.UIBaseCtrl)

function SelectRaceCtrl:Create(param)
  return ClassList.SelectRaceCtrl.new(param)
end

function SelectRaceCtrl:Init(param)
  self.super:Init(param)
  self.TEXT_MAX_LEN = 300
end

function SelectRaceCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self:InitRaceList()
  standReportEvent("49", "MINI_MAP_Match", "-", "view")
end

function SelectRaceCtrl:Refresh()
  self.super:Refresh()
end

function SelectRaceCtrl:Reset()
  self.super:Reset()
end

function SelectRaceCtrl:InitRaceList()
  self:AddWorkImgEvt()
  self:AddTextInputEvt()
  self.view.widgets.confirmBtn:setGrayed(true)
  self.view.widgets.traceCtrl:setSelectedIndex(0)
  self.model:GetRaceListData(function(data)
    if tolua.isnull(self.view.root) then
      return
    end
    if data and 0 < #data then
      self.imgCnt = 0
      self.imgStrs = {}
      local num = #data
      if 2 < num then
        self.view.widgets.raceRowCtrl:setSelectedIndex(1)
      else
        self.view.widgets.raceRowCtrl:setSelectedIndex(0)
      end
      self.view.widgets.raceList:setNumItems(num)
    end
  end)
end

function SelectRaceCtrl:InitRaceSetInfo()
  local raceInfo = self.model:GetRaceInfo()
  if raceInfo and raceInfo.eventId ~= 0 then
    local raceSetId = self.model:GetSetIdByRaceId(raceInfo.eventId)
    if raceSetId then
      self.view.widgets.raceList:setSelectedIndex(raceSetId)
    end
    local traceSetId = self.model:GetSetIdByTraceId(raceInfo.divisionId)
    if traceSetId then
      self.curRaceSelIdx = raceSetId
      self:SetTraceSelect()
      self.view.widgets.traceList:setSelectedIndex(traceSetId)
    end
    local workImgs = raceInfo.imgs
    if workImgs then
      local imgArr = utils.split(workImgs, ",")
      self:SetWorksImages(imgArr)
    end
    local descText = raceInfo.intro
    if descText then
      self.view.widgets.worksDescInput:setText(descText)
      self:SetDescInputText(descText)
    end
    local qqText = raceInfo.qq
    if qqText then
      self.view.widgets.qqNumInput:setText(qqText)
    end
  else
    local mapId = self.model:GetMapId()
    local setdata = GetInst("SelectRaceService"):GetMapRaceData(mapId)
    if setdata and setdata.param then
      local raceSetId = setdata.raceSelIdx
      if raceSetId and raceSetId ~= -1 then
        self.view.widgets.raceList:setSelectedIndex(raceSetId)
      end
      local traceSetId = setdata.traceSelIdx
      if traceSetId and traceSetId ~= -1 then
        self:SetTraceSelect()
        self.view.widgets.traceList:setSelectedIndex(traceSetId)
      end
      local imgs = setdata.imgs
      if imgs and next(imgs) ~= nil then
        for _, picUrl in ipairs(imgs) do
          self:AddWorkImg(picUrl)
        end
      end
      local descText = setdata.param.intro
      if descText then
        self.view.widgets.worksDescInput:setText(descText)
        self:SetDescInputText(descText)
      end
      local qqText = setdata.param.qq
      if qqText then
        self.view.widgets.qqNumInput:setText(qqText)
      end
    end
  end
end

function SelectRaceCtrl:SetWorksImages(imgArr)
  if imgArr and next(imgArr) ~= nil then
    for _, url in ipairs(imgArr) do
      GetInst("RaceSystemServer"):DownloadImg(url, function(picUrl)
        self:AddWorkImg(picUrl)
      end)
    end
  end
end

function SelectRaceCtrl:RaceListItemRenderer(comp, idx, obj)
  local index = idx + 1
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  local data = self.model:GetRaceDataByIdx(index)
  self.view:RenderRaceItem(itemObj, data, index)
  self:AddItemEvt(index, itemObj, data)
end

function SelectRaceCtrl:AddItemEvt(index, itemObj, data)
  GetInst("MiniUIEventDispatcher"):addEventListener(itemObj:getChild("detail_btn"), UIEventType_Click, function(obj, context)
    if data.webUrl then
      open_http_link(data.webUrl, "posting")
    end
    standReportEvent("49", "MINI_MAP_Match", "CompetitionDetail", "click", {
      standby1 = data.eventId
    })
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(itemObj:getChild("clickmask"), UIEventType_Click, function(obj, context)
    if data.contributeStartTime then
      local raceStartTime = data.contributeStartTime
      local mapId = self.model:GetMapId()
      local worldInfo = AccountManager:findWorldDesc(mapId)
      local raceInfo = self.model:GetRaceInfo()
      local mapCreateTime = raceInfo and raceInfo.mapInitTime
      if (not mapCreateTime or mapCreateTime == 0) and worldInfo and worldInfo.createtime then
        mapCreateTime = worldInfo.createtime
      end
      if mapCreateTime and raceStartTime > mapCreateTime then
        local y = tonumber(os.date("%Y", raceStartTime))
        local m = tonumber(os.date("%m", raceStartTime))
        local d = tonumber(os.date("%d", raceStartTime))
        local tipStr = GetS(233017, y, m, d)
        ShowGameTipsWithoutFilter(tipStr)
        return
      end
    end
    local itemCtrl = itemObj:getController("button_ctrl")
    local selIdx = itemCtrl:getSelectedIndex()
    if selIdx == 1 then
      itemCtrl:setSelectedIndex(0)
      self.curRaceSelIdx = -1
    else
      itemCtrl:setSelectedIndex(1)
      self.curRaceSelIdx = index - 1
    end
    self:SetTraceSelect()
    if self.lastRaceCtrl and self.lastRaceCtrl ~= itemCtrl then
      self.lastRaceCtrl:setSelectedIndex(0)
    end
    self.lastRaceCtrl = itemCtrl
    self:CheckBtnIsClicked()
  end)
end

function SelectRaceCtrl:SetTraceSelect()
  self.isSelTrace = false
  if not self.curRaceSelIdx then
    return
  end
  if self.curRaceSelIdx < 0 then
    self.view.widgets.traceCtrl:setSelectedIndex(0)
    return
  end
  local raceIdx = self.curRaceSelIdx + 1
  local traceData = self.model:GetTraceData(raceIdx)
  if traceData and 0 < #traceData then
    self.isSelTrace = true
    if not self.isRenderTrace then
      self.view.widgets.traceList:setNumItems(#traceData)
      self.isRenderTrace = true
    end
    self.view.widgets.traceCtrl:setSelectedIndex(1)
  else
    self.view.widgets.traceCtrl:setSelectedIndex(0)
  end
end

function SelectRaceCtrl:TraceListItemRenderer(comp, idx, obj)
  local raceIdx = self.curRaceSelIdx
  if raceIdx == -1 then
    return
  end
  local index = idx + 1
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  local data = self.model:GetTraceDataByIdx(raceIdx + 1, index)
  self.view:RenderTraceItem(itemObj, data, index)
  GetInst("MiniUIEventDispatcher"):addEventListener(itemObj:getChild("clickmask"), UIEventType_Click, function(obj, context)
    local itemCtrl = itemObj:getController("button_ctrl")
    local selIdx = itemCtrl:getSelectedIndex()
    if selIdx == 1 then
      itemCtrl:setSelectedIndex(0)
      self.curTraceSelIdx = -1
    else
      itemCtrl:setSelectedIndex(1)
      self.curTraceSelIdx = idx
    end
    if self.lastTraceCtrl and self.lastTraceCtrl ~= itemCtrl then
      self.lastTraceCtrl:setSelectedIndex(0)
    end
    self.lastTraceCtrl = itemCtrl
    self:CheckBtnIsClicked()
  end)
end

function SelectRaceCtrl:AddTextInputEvt()
  local textInput = self.view.widgets.worksDescInput
  textInput:setMaxLength(self.TEXT_MAX_LEN)
  GetInst("MiniUIEventDispatcher"):addEventListener(textInput, UIEventType_TextChange, function(obj, context)
    local text = textInput:getText()
    self:SetDescInputText(text)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(textInput, UIEventType_GainFocus, function(obj, context)
    self.view.widgets.descInputTips:setVisible(false)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(textInput, UIEventType_LostFocus, function(obj, context)
    local text = textInput:getText()
    if text == "" then
      self.view.widgets.descInputTips:setVisible(true)
    end
  end)
  local qqNumInput = self.view.widgets.qqNumInput
  GetInst("MiniUIEventDispatcher"):addEventListener(qqNumInput, UIEventType_GainFocus, function(obj, context)
    self.view.widgets.qqInputTips:setVisible(false)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(qqNumInput, UIEventType_LostFocus, function(obj, context)
    local text = qqNumInput:getText()
    if text == "" then
      self.view.widgets.qqInputTips:setVisible(true)
    end
  end)
end

function SelectRaceCtrl:SetDescInputText(text)
  local commentSvrInt = GetInst("CommentSystemInterface")
  if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MultiPlayer) then
    commentSvrInt = GetInst("CommentSystemInterfaceNew")
  end
  local textLen = commentSvrInt:utf8len(string_trim(text))
  self.view.widgets.desNumLbl:setText(textLen .. "/" .. self.TEXT_MAX_LEN)
  self.isInputGray = textLen < 5
  self:CheckBtnIsClicked()
end

function SelectRaceCtrl:CheckBtnIsClicked()
  local isGrayed = self.isInputGray == nil or self.isInputGray or not self.curRaceSelIdx or self.curRaceSelIdx == -1
  if self.isSelTrace then
    isGrayed = isGrayed or not self.curTraceSelIdx or self.curTraceSelIdx == -1
  end
  isGrayed = isGrayed or self.imgCnt < 3
  self.view.widgets.confirmBtn:setGrayed(isGrayed)
  self.view.widgets.confirmBtn:setTouchable(not isGrayed)
end

function SelectRaceCtrl:AddWorkImgEvt()
  gRaceSystemInterface:ResetIndex()
  for idx = 0, 5 do
    local item = self.view.widgets.workimgList:getChildAt(idx)
    if idx == 0 then
      GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_Click, function(obj, context)
        if GetClientInfo():isPC() then
          self.view.root:setTouchable(false)
        end
        gRaceSystemInterface:AddCoverPicture(function(picUrl)
          if picUrl then
            self:AddWorkImg(picUrl)
          end
          self.view.root:setTouchable(true)
        end)
      end)
    else
      item:setVisible(false)
      GetInst("MiniUIEventDispatcher"):addEventListener(item:getChild("del_btn"), UIEventType_Click, function(obj, context)
        self:DelWorkImg(item, idx + 1)
      end)
    end
  end
end

function SelectRaceCtrl:AddWorkImg(picUrl)
  self.imgCnt = self.imgCnt + 1
  self:RefreshWorkList()
  for idx = 1, 5 do
    local workItem = self.view.widgets.workimgList:getChildAt(idx)
    if not workItem:isVisible() then
      workItem:setVisible(true)
      workItem:getChild("img"):setURL(picUrl)
      self.imgStrs[idx] = picUrl
      return
    end
  end
end

function SelectRaceCtrl:DelWorkImg(item, imgIdx)
  self.imgStrs[imgIdx] = nil
  self.imgCnt = self.imgCnt - 1
  item:getChild("img"):setURL("")
  item:setVisible(false)
  self:RefreshWorkList()
end

function SelectRaceCtrl:RefreshWorkList()
  if self.imgCnt <= 3 then
    self.view.widgets.workimgCtrl:setSelectedIndex(0)
  else
    self.view.widgets.workimgCtrl:setSelectedIndex(1)
  end
  local addBtn = self.view.widgets.workimgList:getChildAt(0)
  if self.imgCnt == 5 then
    addBtn:setVisible(false)
  else
    addBtn:setVisible(true)
  end
  self:CheckBtnIsClicked()
end

function SelectRaceCtrl:ConfirmBtnClick()
  local setdata = self:GetSetData()
  if not setdata then
    return
  end
  local cb = self.model:GetCallback()
  if cb then
    cb(setdata.name, setdata.mapOfficialTagList)
  end
  GetInst("MiniUIManager"):CloseUI("SelectRaceAutoGen")
  standReportEvent("49", "MINI_MAP_Match", "CompetitionApply", "click")
end

function SelectRaceCtrl:CloseBtnClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("SelectRaceAutoGen")
  standReportEvent("49", "MINI_MAP_Match", "Close", "click")
end

function SelectRaceCtrl:GetSetData(isTips)
  local raceSelIdx = self.curRaceSelIdx
  local traceSelIdx = self.curTraceSelIdx
  local descText = self.view.widgets.worksDescInput:getText()
  local qqText = self.view.widgets.qqNumInput:getText()
  local setdata = {}
  local param = {}
  local mapId = self.model:GetMapId()
  param.mapId = mapId
  param.intro = descText
  param.qq = qqText
  setdata.param = param
  setdata.raceSelIdx = raceSelIdx
  setdata.imgs = self.imgStrs
  if raceSelIdx ~= -1 then
    local raceData = self.model:GetRaceDataByIdx(raceSelIdx + 1)
    if raceData then
      setdata.name = raceData.name
      setdata.type = raceData.type
      setdata.mapOfficialTagList = raceData.mapOfficialTagList
      param.eventId = raceData.id
      if raceData.type == 2 then
        if not traceSelIdx then
          return
        end
        param.seasonId = raceData.seasonId
        if -1 < traceSelIdx then
          param.divisionId = raceData.divisionList[traceSelIdx + 1].id
          setdata.traceSelIdx = traceSelIdx
        end
      end
    end
  end
  GetInst("SelectRaceService"):SetMapRaceData(mapId, setdata)
  return setdata
end
