local curtainSignFrameCtrl = ClassEx("curtainSignFrameCtrl", ClassList.UIBaseCtrl)

function curtainSignFrameCtrl:Create(param)
  return ClassList.curtainSignFrameCtrl.new(param)
end

function curtainSignFrameCtrl:Init(param)
  self.super:Init(param)
end

function curtainSignFrameCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function curtainSignFrameCtrl:onClose()
  ClientCurGame:setOperateUI(false)
  if m_bIsNeedCloseSignContainer then
    CurMainPlayer:closeContainer()
  end
  GetInst("MiniUIManager"):CloseUI("curtainSignFrameAutoGen")
end

function curtainSignFrameCtrl:onTextChage()
  local content = self.view.widgets.curtainFrameText_sign:getText()
  local maxLen = -1
  if OpenContainer.getMaxLength then
    maxLen = OpenContainer:getMaxLength() or 6
    local strlen, bdef = getStringLength(content, maxLen * 3)
    if bdef then
      content = string.sub(content, 1, strlen)
    end
  end
  if 0 < maxLen and OpenContainer.setFontScale then
    local scale = 1
    local adaptLen = 4
    if adaptLen < #content then
      local function getSingleCharNum()
        if not content or type(content) ~= "string" or #content <= 0 then
          return 0
        end
        local count = 0
        local i, strlen, bDefault = 1, 0, false
        while true do
          local curByte = string.byte(content, i)
          local byteCount = 1
          if 239 < curByte then
            byteCount = 4
          elseif 223 < curByte then
            byteCount = 3
          elseif 128 < curByte then
            byteCount = 2
          else
            byteCount = 1
            count = count + 1
          end
          strlen = strlen + byteCount
          i = i + byteCount
          if i > #content then
            break
          end
        end
        return count
      end
      
      local min_scale = 0.65
      local singleCharNum = getSingleCharNum()
      if adaptLen < singleCharNum and 0 < maxLen then
        scale = 1 - (singleCharNum - adaptLen) / (maxLen * 3 - adaptLen)
      end
      if min_scale > scale then
        scale = min_scale
      end
    end
    OpenContainer:setFontScale(scale)
  end
  if CheckFilterString(content) or FilterMgr.GetFilterScore(content) or DefMgr:filterString(content) ~= content then
    local lth = #content
    self.view.widgets.curtainFrameText_sign:setText(string.rep("*", #content) or "")
    ShowGameTips(GetS(121), 3)
    return
  end
  self.view.widgets.curtainFrameText_sign:setText(content)
end

function curtainSignFrameCtrl:onSave(dontClose)
  local content = self.view.widgets.curtainFrameText_sign:getText()
  local beforeFilterStr = content
  local holdBackup = content
  if content then
    if CheckFilterString(content) or FilterMgr.GetFilterScore(content) or DefMgr:filterString(holdBackup) ~= content then
      local lth = #content
      self.view.widgets.curtainFrameText_sign:setText(string.rep("*", #content) or "")
      ShowGameTips(GetS(121), 3)
    else
      local jsonstr = JSON:encode(content)
      if not CheckFilterString(jsonstr) and not C_GetFilterScore(jsonstr) and OpenContainer then
        local x, y, z = self.m_blockpos.x, self.m_blockpos.y, self.m_blockpos.z
        ReqCheckString(content, {
          content = content,
          callfunc = function()
            local potContainer
            if CurWorld then
              potContainer = CurWorld:getContainerMgr():getSignsContainer(x, y, z)
            end
            if potContainer then
              potContainer:setText(content)
              OpenContainer:setText(content)
              if ClientCurGame then
                ClientCurGame:getMainPlayer():closeContainer()
              end
            end
          end
        }, nil, "in_game_item")
      end
      local filterBackupStr = DefMgr:filterString(holdBackup)
      if holdBackup ~= nil and holdBackup ~= "" and filterBackupStr ~= holdBackup then
        beforeFilterStr = holdBackup
      end
      if content and beforeFilterStr ~= content then
        ShowGameTips(GetS(10647), 3)
      end
    end
  end
  if not dontClose then
    m_bIsNeedCloseSignContainer = false
    self:ReportBlackboardContent()
  end
end

function curtainSignFrameCtrl:ReportBlackboardContent()
  local content = self.view.widgets.curtainFrameText_sign:getText()
  if content and 0 < #content then
    content = gFunc_urlEscape(content)
  else
    return
  end
  local ver_ = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) or "nil"
  local apiId = GetClientInfo():GetAppId()
  local url = mapservice.getserver() .. "/miniw/map/?act=send_blackboard"
  url = UrlAddAuth(url)
  url = url .. "&content=" .. content
  if ClientCurGame and ClientCurGame:getHostUin() then
    url = url .. "&host_uin=" .. ClientCurGame:getHostUin()
  end
  url = url .. "&worldid=" .. CurWorld:getOWID()
  if not IsRoomClient() then
    local worldDesc = AccountManager:findWorldDesc(CurWorld:getOWID())
    if worldDesc then
      if worldDesc.fromowid and worldDesc.fromowid ~= 0 then
        fromowid = worldDesc.fromowid
      else
        fromowid = worldDesc.worldid
      end
    end
  else
    fromowid = DeveloperFromOwid
  end
  url = url .. "&fromowid=" .. fromowid
  ns_http.func.rpc(url, nil, nil, nil, true)
end

function curtainSignFrameCtrl:Refresh()
  self.super:Refresh()
end

function curtainSignFrameCtrl:Reset()
  self.super:Reset()
end

function curtainSignFrameCtrl:Remove()
  self.super:Reset()
end

function curtainSignFrameCtrl:FGUIHandleEvent(eventName)
end
