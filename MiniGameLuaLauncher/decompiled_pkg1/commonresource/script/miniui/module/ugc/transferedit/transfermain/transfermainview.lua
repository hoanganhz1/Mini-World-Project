local TransferMainView = Class("TransferMainView", ClassList.UIBaseView)

function TransferMainView:Create(param)
  return ClassList.TransferMainView.new(param)
end

function TransferMainView:Init(param)
  self.super:Init(param)
  self:GetHandleNodes()
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(20)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function TransferMainView:InitView()
  self.widgets.lblTitle:setText(GetS(21509))
  self.widgets.listTransferInfo:setVirtual()
  self.widgets.listTransferRule:setVirtual()
  self:SetTransferInfoListNum(0)
  self:SetTransferRuleListNum(0)
  self:SetTransferTypeBtn(true)
  self:SetTransferSwitchBtn(false)
  local uin = AccountManager:getUin()
  if GetInst("MembersSysMgr"):IsMemberByUin(tonumber(uin)) then
    self.widgets.rlbTips:setColor({
      r = 255,
      g = 21,
      b = 21
    })
    self.widgets.rlbActive:setColor({
      r = 255,
      g = 21,
      b = 21
    })
  end
end

function TransferMainView:SetTransferInfoListNum(num)
  self.widgets.listTransferInfo:setNumItems(num or 0)
end

function TransferMainView:SetTransferInfoSelectIndex(idx)
  if idx and type(idx) == "number" and -1 < idx then
    self.widgets.listTransferInfo:setSelectedIndex(idx)
  end
end

function TransferMainView:SetTransferRuleListNum(num)
  self.widgets.listTransferRule:setNumItems(num or 0)
end

function TransferMainView:SetTransferRuleSelectIndex(idx)
  if idx and type(idx) == "number" and -1 < idx then
    self.widgets.listTransferRule:setSelectedIndex(idx)
  end
end

function TransferMainView:SetMainTitleInfo(info)
  local name = info.TransferName
  local tips = info.TransferTip
  self.widgets.ilbName:setText(name)
  self.widgets.ilbTipsContent:setText(tips)
end

function TransferMainView:SetTransferTypeBtn(isOpen)
  local lblTitle = self.widgets.btnSwitchType:getChild("title")
  if isOpen then
    lblTitle:setText(GetS(21510))
  else
    lblTitle:setText(GetS(21511))
  end
end

function TransferMainView:SetTransferSwitchBtn(isOpen)
  local lblTitle = self.widgets.btnActiveSwitch:getChild("title")
  if isOpen then
    lblTitle:setText(GetS(21742))
  else
    lblTitle:setText(GetS(21743))
  end
end
