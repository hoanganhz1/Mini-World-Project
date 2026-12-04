local ChatBubbleCtrl = Class("ChatBubbleCtrl", ClassList.UIBaseCtrl)

function ChatBubbleCtrl:Create(param)
  return ClassList.ChatBubbleCtrl.new(param)
end

function ChatBubbleCtrl:Init(param)
  self.super:Init(param)
  self.bubbleCfg = nil
  self.bubbleCount = 0
end

function ChatBubbleCtrl:Start()
  self.super:Start()
  self.view:InitView()
  local param = self.model:GetIncomingParam()
  local target = param.target
  self.selectCallfn = param.selectCallfn
  self.view:SetPos(target)
end

function ChatBubbleCtrl:Refresh()
  self.super:Refresh()
  self.bubbleCfg = GetInst("ChatBubbleMgr"):GetChatPhraseCfgByCurrentLanguage()
  self.view:InitPhraseList()
end

function ChatBubbleCtrl:Reset()
  self.super:Reset()
  self.bubbleCfg = nil
  self.bubbleCount = 0
end

function ChatBubbleCtrl:FGUIHandleEvent(eventName)
end

function ChatBubbleCtrl:Btn_maskClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("ChatBubbleAutoGen")
end

function ChatBubbleCtrl:PhraseListItemRenderer(comp, idx, obj)
  print("ChatBubbleCtrl:PhraseListItemRenderer idx:", idx)
  idx = idx + 1
  obj = tolua.cast(obj, "miniui.GComponent")
  local btn = tolua.cast(obj, "miniui.GButton")
  btn:setCustomData(idx)
  local text = obj:getChild("text")
  local talkText = self.bubbleCfg[idx]
  local emojiSize = {width = 24, height = 24}
  print("ChatBubbleCtrl:PhraseListItemRenderer talkText:", talkText)
  local transeStr = GenerateUBBStr(TransferStrToEmoji(talkText, emojiSize))
  print("ChatBubbleCtrl:PhraseListItemRenderer transeStr:", transeStr)
  text:setText(transeStr)
  local btn_width = btn:getWidth()
  local list_width = self.view.widgets.frameList:getWidth()
  if btn_width > list_width then
    self.view:SetPhraseListSize(btn_width)
  end
end

function ChatBubbleCtrl:PhraseListClickItem(obj, context)
  local itemNode = tolua.cast(context:getData(), "miniui.GComponent")
  local clickIndex = itemNode:getCustomData()
  local talkText = self.bubbleCfg[clickIndex]
  if self.selectCallfn then
    self.selectCallfn(talkText)
  end
  GetInst("MiniUIManager"):CloseUI("ChatBubbleAutoGen")
end

function ChatBubbleCtrl:SendPhraseBtnClicked(index, isPhrase)
  local curTime = os.time()
  if curTime - preTime < intervalTime then
    ShowGameTips(GetS(1129))
    return
  end
  preTime = curTime
  local curIndex
  local effTime = 40
  if isPhrase then
    curIndex = this:GetParentFrame():GetClientID()
    local frameObj = getglobal(this:GetParentFrame():GetName() .. "Effect")
    if frameObj then
      frameObj:SetUVAnimation(effTime, false)
    end
  else
    curIndex = index or this:GetClientID()
    local frameObj = getglobal(this:GetName() .. "Effect")
    if frameObj then
      frameObj:SetUVAnimation(effTime, false)
    end
  end
  local useClientStr, phlist = PhraseLibraryFrameUnFold_UseClientStr()
  if useClientStr and phlist[curIndex] and not curIndex ~= 10 then
    SpamPreventionPresenter:requestSendChat(phlist[curIndex])
  else
    local key = "&"
    local text = key .. curIndex
    SpamPreventionPresenter:requestSendChat(text)
  end
  inGameReportMgr:GetInst():addOneQuickTalkCount()
  Homeland_StandReportSingleEvent("PHRASE", "ShortcutPhraseShow", "click", {})
end

function ChatBubbleCtrl:FrameListItemRenderer(comp, idx, obj)
  idx = idx + 1
  obj = tolua.cast(obj, "miniui.GComponent")
  local bkg = obj:getChild("img_bkg")
  local img = obj:getChild("ld_img")
  local text = obj:getChild("lb_text")
  local name = obj:getChild("lb_Name")
  local select = obj:getChild("img_Select")
  local content = obj:getChild("lb_Content")
  local time = obj:getChild("icon_time")
  local btn_select = obj:getChild("btn_select")
  local itemDefs = GetInst("ChatBubbleMgr"):GetChatBubbleItemDefs(self.bubbleCfg[idx])
  local itemData = self.bubbleCfg[idx].Items[1]
  local cfgData = self.bubbleCfg[idx]
  if self.bubbleCfg and itemDefs and itemData and cfgData then
    if cfgData.isGet then
      bkg:setURL("ui://ChatBubble/image/board_more_bright")
    else
      bkg:setURL("ui://ChatBubble/image/board_more_grey")
    end
    local photo = itemData.photo or "bubble_def"
    img:setURL("ui://ChatBubble/bubble/" .. photo)
    text:setText(GetS(itemData.SentenceID) or "")
    local textColor = {
      r = itemData.Color[1] or 250,
      g = itemData.Color[2] or 122,
      b = itemData.Color[3] or 15
    }
    text:setColor(textColor)
    local showName = 0 < #itemDefs and itemDefs[1].Name or self.bubbleCfg[idx].Name
    name:setText(showName)
    select:setVisible(false)
    time:setVisible(false)
    if GetInst("ChatBubbleMgr"):GetCurrentUsingBubble() == itemData.BubbleID then
      select:setVisible(true)
    end
    if itemData.Type == 1 then
      content:setVisible(true)
      local bMember, bOnExper = GetInst("MembersSysMgr"):IsMember()
      if bMember then
        if bOnExper then
          local bOnExp, days = GetInst("MembersSysMgr"):GetExperLeftTime()
          content:setText(days)
          time:setVisible(true)
        else
          content:setText("\228\188\154\229\145\152\231\148\159\230\149\136\228\184\173")
        end
      else
        content:setVisible(false)
      end
    else
      content:setVisible(false)
    end
    if not tolua.isnull(btn_select) then
      self:RemoveListener(btn_select)
      local key = GetInst("MiniUIEventDispatcher"):addEventListener(btn_select, UIEventType_Click, function(obj, context)
        if cfgData.isGet then
          GetInst("ChatBubbleMgr"):ReqSetCurrentBubbleUse(cfgData.BubbleID, function(ret)
            if ret and ret.ret == 0 then
              self.view.widgets.frameList:refreshVirtualList()
            end
          end)
        elseif (not RoomInteractiveData or not RoomInteractiveData:IsSocialHallRoom()) and cfgData.Type == 1 then
          MessageBox(5, GetS(70784), function(btn)
            if btn == "left" then
              GetInst("MembersSysMgr"):ToMembersPayView(nil, onOpenShopSetFrameLevel, onCloseShopSetFrameLevel)
              GetInst("MiniUIManager"):CloseUI("ChatBubbleAutoGen")
            end
          end)
        end
      end)
      btn_select:setCustomData({
        key = tonumber(key)
      })
    end
  end
end

function ChatBubbleCtrl:RemoveListener(btn)
  local keydata = btn:getCustomData() or nil
  if keydata then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, keydata.key)
  end
end
