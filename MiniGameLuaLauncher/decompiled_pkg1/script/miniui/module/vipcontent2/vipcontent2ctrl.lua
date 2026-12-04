local VipContent2Ctrl = Class("VipContent2Ctrl", ClassList.UIBaseCtrl)

function VipContent2Ctrl:Create(param)
  return ClassList.VipContent2Ctrl.new(param)
end

function VipContent2Ctrl:Init(param)
  self.super:Init(param)
end

function VipContent2Ctrl:Start()
  self.super:Start()
end

function VipContent2Ctrl:Refresh()
  self.super:Refresh()
  self.view:SetBg()
  self:SetListNum()
  self.view:RefreshPrivilege(#ns_business_config.vip_cfg.VipPrivilege)
  self.view:RefreshMember(GetInst("MembersSysMgr"):IsMember())
  standReportEvent("22", "SHOP_MINIVIP", GetInst("MembersSysMgr"):IsMember() and "NewMiniVipRenew" or "NewMiniVipBuy", "view")
end

function VipContent2Ctrl:Reset()
  self.super:Reset()
end

function VipContent2Ctrl:FGUIHandleEvent(eventName)
end

function VipContent2Ctrl:CloseBtnClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("VipContent2AutoGen", true)
  GetInst("MiniUIManager"):ShowUI("OrderSwitchAutoGen")
end

function VipContent2Ctrl:Btn_ruleClick(obj, context)
  GetInst("UIManager"):Open("CommonHelp", {
    textTitle = DefMgr:getStringDef(41072),
    textContent = GetS(70781)
  })
end

function VipContent2Ctrl:Btn_buyClick(obj, context)
  standReportEvent("22", "SHOP_MINIVIP", GetInst("MembersSysMgr"):IsMember() and "NewMiniVipRenew" or "NewMiniVipBuy", "click")
  GetInst("MiniUIManager"):OpenUI("VipPayment", "miniui/miniworld/VipContent2", "VipPaymentAutoGen")
end

function VipContent2Ctrl:PriviligeItemRenderer(comp, idx, obj)
  if not GetInst("MiniUIManager"):IsShown("VipContent2") then
    return
  end
  idx = idx + 1
  local config = ns_business_config.vip_cfg.VipPrivilege
  if config then
    local item = tolua.cast(obj, "miniui.GComponent")
    local index = item:getChild("index")
    index:setText(idx)
    local body = item:getChild("body")
    local rotation = idx % 2 * 3.79 * (idx % 4 - 2)
    body:setRotation(rotation)
    local name = body:getChild("name")
    local desc = body:getChild("desc")
    local icon = body:getChild("icon")
    local btn_use = body:getChild("btn_use")
    btn_use:setVisible(config[idx].UseButton == 1 and GetInst("MembersSysMgr"):IsMember())
    name:setText(config[idx].TitleString)
    desc:setText(config[idx].Des)
    
    local function isFileExist(path)
      if gFunc_isFileExist(path) then
        return true
      elseif GetClientInfo():isApple() then
        local pic = string.gsub(path, ".png", ".pvr")
        return gFunc_isFileExist(pic)
      elseif GetClientInfo():isAndroid() then
        local pic = string.gsub(path, ".png", ".ktx")
        return gFunc_isFileExist(pic)
      end
      return false
    end
    
    if config[idx].Pic ~= "" and isFileExist(config[idx].Pic) then
      icon:setURL(config[idx].Pic)
    else
      icon:setURL("ui/mobile/texture0/bigtex/img_vipdefault.png")
    end
    local keydata = btn_use:getCustomData() or nil
    if keydata then
      GetInst("MiniUIEventDispatcher"):removeEventListener(btn_use, keydata.key)
    end
    if btn_use:isVisible() then
      local enableBtn = false
      local btn_onClick
      if config[idx].Privilege == 1 then
        local curUseSkinId = AccountManager:getRoleSkinModel()
        if config[idx].Details ~= curUseSkinId then
          enableBtn = true
          
          function btn_onClick()
            local refreshDuration = 2
            if self.lastoptime == nil then
              self.lastoptime = 0
            end
            local nowtime = AccountManager:getSvrTime()
            local duration = nowtime - self.lastoptime
            if refreshDuration > duration then
              ShowGameTips(GetS(1000213))
              return
            end
            self.lastoptime = nowtime
            standReportEvent("22", "SHOP_MINIVIP", "VipSkinUseButton", "click", {
              standby1 = config[idx].Details
            })
            local skinDef = GetInst("ShopDataManager"):GetSkinDefById(config[idx].Details)
            GetInst("MembersSysMgr"):ReqSetPrivilege(1, 2, skinDef.ID, function()
              threadpool:work(function()
                GetInst("UIManager"):GetCtrl("Shop"):UseNormalSkin({isUsed = false, skinDef = skinDef})
                self:SetListNum()
              end)
            end)
          end
        end
      elseif config[idx].Privilege == 4 then
        local curHeadBoxId = AccountManager:getHeadFrameId()
        local curSel = g_heads_frame_config_map[config[idx].Details]
        if curHeadBoxId ~= curSel.FrameID then
          enableBtn = true
          
          function btn_onClick()
            standReportEvent("22", "SHOP_MINIVIP", "VipUseButtonHeadFrame", "click")
            GetInst("MembersSysMgr"):ReqSetPrivilege(1, 1, curSel.FrameID, function(ret)
              GetInst("ShopService"):UseChangeSkinHeadFrame(curSel.FrameID, function()
                self:SetListNum()
              end)
            end)
          end
        end
      elseif config[idx].Privilege == 5 then
        local ChatBubbleMgr = GetInst("ChatBubbleMgr")
        local curBubble = ChatBubbleMgr:GetCurrentUsingBubble()
        local bubble_data = GetInst("ChatBubbleMgr"):GetChatBubbleCfgItemById(curBubble)
        if bubble_data.Type ~= config[idx].Details then
          enableBtn = true
          
          function btn_onClick()
            standReportEvent("22", "SHOP_MINIVIP", "VipUseButtonChatBubble", "click")
            ChatBubbleMgr:ReqSetCurrentBubbleUse(config[idx].Details, function(ret)
              self:SetListNum()
            end)
          end
        end
      end
      if enableBtn then
        local key = GetInst("MiniUIEventDispatcher"):addEventListener(btn_use, UIEventType_Click, function(obj, context)
          if btn_onClick then
            btn_onClick()
          end
        end)
        btn_use:setCustomData({
          key = tonumber(key)
        })
        btn_use:setTouchable(true)
        btn_use:setTitle(GetS(71049))
        btn_use:getChild("n0"):setVisible(true)
        btn_use:setTitleColor({
          r = 160,
          g = 86,
          b = 58
        })
      else
        btn_use:setTouchable(false)
        btn_use:setTitle(GetS(8014))
        btn_use:getChild("n0"):setVisible(false)
        btn_use:setTitleColor({
          r = 148,
          g = 124,
          b = 156
        })
      end
    end
  end
end

function VipContent2Ctrl:SetListNum()
  if not tolua.isnull(self.view.widgets.list_privilige) then
    self.view.widgets.list_privilige:setNumItems(#ns_business_config.vip_cfg.VipPrivilege)
  end
end

function VipContent2Ctrl:SetCloseBtnVisible(bVisible)
  self.view:SetCloseBtnVisible(bVisible)
end
