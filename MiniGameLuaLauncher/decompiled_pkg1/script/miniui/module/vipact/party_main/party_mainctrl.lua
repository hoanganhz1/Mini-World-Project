local Party_mainCtrl = Class("Party_mainCtrl", ClassList.UIBaseCtrl)

function Party_mainCtrl:Create(param)
  return ClassList.Party_mainCtrl.new(param)
end

function Party_mainCtrl:Init(param)
  self.super:Init(param)
end

function Party_mainCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function Party_mainCtrl:Refresh()
  self.super:Refresh()
  self:InitAvatar()
end

function Party_mainCtrl:Reset()
  self.super:Reset()
  self:ResetAvatar()
end

function Party_mainCtrl:FGUIHandleEvent(eventName)
end

function Party_mainCtrl:Btb_backClick()
  GetInst("MiniUIManager"):CloseUI("Party_mainAutoGen", true)
end

function Party_mainCtrl:Btn_groupClick()
  if GetInst("VipActDataManager"):IsOpen() then
    GetInst("VipActDataManager"):GetGroupInfo(function(msg)
      if not GetInst("MiniUIManager"):IsShown("Party_main") then
        return
      end
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common",
        "miniui/miniworld/common_comp"
      })
      GetInst("MiniUIManager"):OpenUI("Member_group", "miniui/miniworld/Member_group", "Member_groupAutoGen", {
        fullScreen = {
          Type = "Normal",
          bkgName = "loader_vip_bg01"
        }
      })
    end)
  else
    ShowGameTipsWithoutFilter(GetS(171214))
  end
end

function Party_mainCtrl:Btn_pointsClick()
  if GetInst("VipActDataManager"):IsOpen() then
    GetInst("VipActDataManager"):GetGroupInfo(function(msg)
      if not GetInst("MiniUIManager"):IsShown("Party_main") then
        return
      end
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common",
        "miniui/miniworld/common_comp"
      })
      GetInst("MiniUIManager"):OpenUI("Integral_task", "miniui/miniworld/Member_group", "Integral_taskAutoGen", {
        fullScreen = {
          Type = "Normal",
          bkgName = "loader_img_Member_group_bg10"
        }
      })
    end)
  else
    ShowGameTipsWithoutFilter(GetS(171214))
  end
end

function Party_mainCtrl:Btn_luckygiftClick()
  ShowGameTipsWithoutFilter(GetS(171201))
end

function Party_mainCtrl:InitAvatar()
  self.bodyData = UIActorBodyManager:getSkinBodyWithoutCache(193)
  if not self.view.root:getChild("loader3d_model01").getOrInitModelView then
    return
  end
  local modelView = self.view.root:getChild("loader3d_model01"):getOrInitModelView()
  if modelView then
    modelView:attachActorBody(self.bodyData, 0, false)
    modelView:setRotateAngle(-5)
  end
  self.bodyData2 = UIActorBodyManager:getSkinBodyWithoutCache(192)
  if not self.view.root:getChild("loader3d_model02").getOrInitModelView then
    return
  end
  local modelView2 = self.view.root:getChild("loader3d_model02"):getOrInitModelView()
  if modelView2 then
    modelView2:attachActorBody(self.bodyData2, 0, false)
    modelView2:setRotateAngle(5)
  end
end

function Party_mainCtrl:ResetAvatar()
  if self.bodyData then
    self.view.root:getChild("loader3d_model01"):getOrInitModelView():detachActorBody(self.bodyData, 0)
    UIActorBodyManager:releaseSkinBodyWithoutCache(self.bodyData)
    self.bodyData = nil
  end
  if self.bodyData2 then
    self.view.root:getChild("loader3d_model02"):getOrInitModelView():detachActorBody(self.bodyData2, 0)
    UIActorBodyManager:releaseSkinBodyWithoutCache(self.bodyData2)
    self.bodyData2 = nil
  end
end

return Party_mainCtrl
