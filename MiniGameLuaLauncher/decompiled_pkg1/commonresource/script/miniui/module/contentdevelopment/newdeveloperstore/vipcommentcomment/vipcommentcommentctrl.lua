local VIPCommentCommentCtrl = Class("VIPCommentCommentCtrl", ClassList.UIBaseCtrl)

function VIPCommentCommentCtrl:Create(param)
  return ClassList.VIPCommentCommentCtrl.new(param)
end

function VIPCommentCommentCtrl:Init(param)
  self.super:Init(param)
end

function VIPCommentCommentCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.view:SetParam(self.model:GetVipInfo().Vipinfo, self.model:GetAuthorUin(), self.model:GetOneMonthCustnum(), self.model:GetIsUpLoad())
  GetInst("NewDeveloperStoreInterface"):VipShowReport("_", "view")
  GetInst("NewDeveloperStoreInterface"):VipShowReport("PurchaseButton", "view")
end

function VIPCommentCommentCtrl:Refresh()
  self.super:Refresh()
end

function VIPCommentCommentCtrl:Reset()
  self.super:Reset()
end

function VIPCommentCommentCtrl:Remove()
  self.super:Reset()
end

function VIPCommentCommentCtrl:FGUIHandleEvent(eventName)
end

function VIPCommentCommentCtrl:BuybttonClick(obj, context)
  GetInst("NewDeveloperStoreInterface"):VipShowReport("PurchaseButton", "click")
  if self.model:GetIsUpLoad() then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/VipContent2"
    })
    local param = self.model:GetParam()
    local owid = self.model:GetMapid()
    
    function param.callfun(ret, viptype)
      if ret and ret.ret == 0 and ret.data then
        GetInst("NewDeveloperStoreInterface"):VipShowReport("PurchaseButton", "purchase_succeed", viptype)
      else
        GetInst("NewDeveloperStoreInterface"):VipShowReport("PurchaseButton", "purchase_failed", viptype)
      end
      local ttype = viptype
      if 2 <= ttype then
        ttype = 2
      end
      GetInst("NewDeveloperStoreInterface"):SetVip(ttype)
    end
    
    GetMapWorkSpaceInfo(owid, function(ret)
      if ret and ret[owid] then
        local studioinfo = ret[owid].studio or {}
        if studioinfo.id then
          param.studioid = studioinfo.id
          param.studioleader = studioinfo.leader
        end
        GetInst("MiniUIManager"):AddPackage({
          "miniui/miniworld/common_comp",
          "miniui/miniworld/common"
        })
        GetInst("MiniUIManager"):OpenUI("VipPayment", "miniui/miniworld/VipContent2", "VipPaymentAutoGen", param)
      end
    end)
  else
    ShowGameTipsWithoutFilter(GetS(23048), 3)
  end
end

function VIPCommentCommentCtrl:FeedBackClick(obj, context)
  GetInst("UIManager"):Open("Feedback")
end
