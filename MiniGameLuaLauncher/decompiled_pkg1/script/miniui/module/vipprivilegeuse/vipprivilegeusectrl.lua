local VipPrivilegeUseCtrl = Class("VipPrivilegeUseCtrl", ClassList.UIBaseCtrl)

function VipPrivilegeUseCtrl:Create(param)
  return ClassList.VipPrivilegeUseCtrl.new(param)
end

function VipPrivilegeUseCtrl:Init(param)
  self.super:Init(param)
end

function VipPrivilegeUseCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function VipPrivilegeUseCtrl:Refresh()
  self.super:Refresh()
  standReportEvent("22", "VIP_AUTO_REPLACE_SHOW", "-", "view")
end

function VipPrivilegeUseCtrl:Reset()
  self.super:Reset()
end

function VipPrivilegeUseCtrl:FGUIHandleEvent(eventName)
end

function VipPrivilegeUseCtrl:Button_closeClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("VipPrivilegeUseAutoGen", true)
end

function VipPrivilegeUseCtrl:Button_cancelClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("VipPrivilegeUseAutoGen", true)
end

function VipPrivilegeUseCtrl:Button_sureClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("VipPrivilegeUseAutoGen", true)
  self:UseSkin()
  self:UseHeadFrame()
  self:UseChatBubble()
  self:UseVipEntry()
  standReportEvent("22", "VIP_AUTO_REPLACE_SHOW", "ConfirmButton", "click")
end

function VipPrivilegeUseCtrl:UseSkin()
  local vipConfig = ns_shop_config2.VipSystemConfig
  local skinID = 0
  if t_exhibition.playerinfo.gender == 1 then
    skinID = vipConfig and vipConfig.Privilege and vipConfig.Privilege.manskinID or 0
  else
    skinID = vipConfig and vipConfig.Privilege and vipConfig.Privilege.womanskinID or 0
  end
  local skinDef = GetInst("ShopDataManager"):GetSkinDefById(skinID)
  if skinDef then
    GetInst("MembersSysMgr"):ReqSetPrivilege(1, 2, skinDef.ID, function(ret)
      if ret and ret.ret == 0 then
        if not GetInst("UIManager"):GetCtrl("Shop") then
          local shoptabDta = GetInst("ShopDataManager"):getTabData()
          ShopJumpTabView(shoptabDta.commend)
          GetInst("UIManager"):GetCtrl("Shop"):CloseBtnClicked()
        end
        GetInst("UIManager"):GetCtrl("Shop"):UseNormalSkin({isUsed = false, skinDef = skinDef})
      end
    end)
  end
end

function VipPrivilegeUseCtrl:UseHeadFrame()
  local curHeadFrameID = AccountManager:getHeadFrameId()
  local vipConfig = ns_shop_config2.VipSystemConfig
  local headFrameID = vipConfig and vipConfig.Privilege and vipConfig.Privilege.headframeID or 0
  if curHeadFrameID ~= headFrameID then
    GetInst("MembersSysMgr"):ReqSetPrivilege(1, 1, headFrameID, function(ret)
      if ret and ret.ret == 0 then
        GetInst("ShopService"):UseChangeSkinHeadFrame(headFrameID)
      end
    end)
  end
end

function VipPrivilegeUseCtrl:UseChatBubble()
  local vipConfig = ns_shop_config2.VipSystemConfig
  local bubbleID = vipConfig and vipConfig.Privilege and vipConfig.Privilege.chatbubbleID or 0
  GetInst("ChatBubbleMgr"):ReqSetCurrentBubbleUse(bubbleID)
end

function VipPrivilegeUseCtrl:UseVipEntry()
  local vipConfig = ns_shop_config2.VipSystemConfig
  local broadcastID = vipConfig and vipConfig.Privilege and vipConfig.Privilege.broadcastID or 0
  GetInst("BroadcastMgr"):ReqUseBroadcast(broadcastID)
end
