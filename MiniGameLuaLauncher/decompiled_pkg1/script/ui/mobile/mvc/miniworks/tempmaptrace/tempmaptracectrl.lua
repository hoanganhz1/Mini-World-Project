local TempMapTraceCtrl = ClassEx("TempMapTraceCtrl", ClassList.UIBaseCtrl)

function TempMapTraceCtrl:Create(param)
  return ClassList.TempMapTraceCtrl.new(param)
end

function TempMapTraceCtrl:Init(param)
  self.m_gid = 0
  self.m_pid = 0
  self.m_uiAdaptData = {}
end

function TempMapTraceCtrl:Refresh()
  local _externalParam = self.model:GetIncomingParam()
  local _oriMapInfo = _externalParam.map
  if _oriMapInfo then
    self.m_gid = _oriMapInfo.gwid
    self.m_pid = _oriMapInfo.pwid
    if self.m_pid == self.m_gid then
      self.m_pid = 0
    end
    local _ids = {}
    if self.m_gid and self.m_gid ~= 0 then
      table.insert(_ids, self.m_gid)
    end
    if self.m_pid and self.m_pid ~= 0 then
      table.insert(_ids, self.m_pid)
    end
    ReqMapInfo(_ids, function(pMaps)
      self:RefreshListByData(pMaps)
    end)
  end
end

function TempMapTraceCtrl:RefreshListByData(pMaps)
  local function _getAdaptData()
    for i = 1, #pMaps do
      if pMaps[i].owid == self.m_gid then
        table.insert(self.m_uiAdaptData, pMaps[i])
      elseif pMaps[i].owid == self.m_pid then
        table.insert(self.m_uiAdaptData, pMaps[i])
      end
    end
  end
  
  _getAdaptData()
  print("jujujujuju")
  print(self.m_uiAdaptData)
  for i = 1, #self.m_uiAdaptData do
    local _data = self.m_uiAdaptData[i]
    if i > self.view.m_maxItemCount then
      break
    end
    if HasUIFrame("TempMapTraceContentListEntry" .. i) then
      local _item = getglobal("TempMapTraceContentListEntry" .. i)
      _item:Show()
      local _mapName = getglobal("TempMapTraceContentListEntry" .. i .. "Name")
      local _anthorName = getglobal("TempMapTraceContentListEntry" .. i .. "AuthorName")
      local _time = getglobal("TempMapTraceContentListEntry" .. i .. "ReleaseTime")
      local _oriAnthorTag = getglobal("TempMapTraceContentListEntry" .. i .. "AuthorTag")
      local _mapType = getglobal("TempMapTraceContentListEntry" .. i .. "TypeTagText")
      _mapName:SetText(_data.name)
      _anthorName:SetText(string.format("%s:%s(%s)", GetS(352), _data.author_name, tostring(_data.author_uin)))
      local time = os.date("%Y-%m-%d %H:%M:%S", _data.share_version)
      _time:SetText(time)
      if _data.pwid == 0 and 0 < _data.temptype then
        _oriAnthorTag:Show()
      else
        _oriAnthorTag:Hide()
      end
      local gameLabel = tonumber(_data.label) or 0
      if gameLabel == 0 then
        gameLabel = GetLabel2Owtype(_data.worldtype or 0)
      end
      SetRoomTag(nil, _mapType, gameLabel, nil)
      GetMapThumbnail(_data, "TempMapTraceContentListEntry" .. i .. "Pic")
    end
  end
  if #self.m_uiAdaptData == 0 then
    getglobal("TempMapTraceNothingText"):Show()
  else
    getglobal("TempMapTraceNothingText"):Hide()
  end
end

function TempMapTraceCtrl:Reset()
  self.view:hideAllItem()
  self.m_gid = 0
  self.m_pid = 0
  self.m_uiAdaptData = {}
  getglobal("TempMapTraceNothingText"):Hide()
end

function TempMapTraceCtrl:Show()
end

function TempMapTraceCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function TempMapTraceCtrl:OnClickCheck()
  print("TempMapTraceCtrl:OnClickCheck")
  local parentFrame = this:GetParentFrame()
  local clientId = parentFrame:GetClientID()
  ShowMiniWorksMapDetail(self.m_uiAdaptData[clientId])
  GetInst("UIManager"):Close(self.define.uiName)
end
