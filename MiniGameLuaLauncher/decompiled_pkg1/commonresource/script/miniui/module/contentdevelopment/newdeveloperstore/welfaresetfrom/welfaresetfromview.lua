local WelfareSetFromView = Class("WelfareSetFromView", ClassList.UIBaseView)

function WelfareSetFromView:Create(param)
  return ClassList.WelfareSetFromView.new(param)
end

function WelfareSetFromView:Init(param)
  self.super:Init(param)
  self.currentitemId = 0
end

function WelfareSetFromView:InitView()
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(2000)
  self.widgets.rewardNumInput:setKeyboardType(4)
  self.widgets.consumeNumInput:setKeyboardType(4)
  self.widgets.indateNumInput:setKeyboardType(4)
end

function WelfareSetFromView:RefreshView(curData)
  if not curData then
    print("lwtaoP WelfareSetFromView RefreshView error", debug.traceback())
    return
  end
  if curData.curItemId then
    self.widgets.StateCtr:setSelectedIndex(1)
    self:SetItem(curData.curItemId)
  else
    self.widgets.StateCtr:setSelectedIndex(0)
    self.widgets.IcoCtr:setSelectedIndex(0)
    self.widgets.btn_submit:setGrayed(true)
    self.widgets.btn_submit:setTouchable(false)
  end
  self.widgets.rewardNumInput:setText(curData.curRewardNum)
  self:SetConditionIdx(curData.curConditionType)
  self:SetPeriodIdx(curData.curLoginPeriod)
  self:SetConsumeTypeIdx(curData.curConsumeType)
  self.widgets.consumeNumInput:setText(curData.curConsumeNum)
  self.widgets.indateNumInput:setText(curData.curIndateNum)
  local conditionTypeTbl = self.define.conditionTypeTbl
  if curData.curConditionType == conditionTypeTbl.login then
    self:SetPeriodIdx(curData.curLoginPeriod)
  elseif curData.curConditionType == conditionTypeTbl.consume then
    self:SetConsumeTypeIdx(curData.curConsumeType)
    self.widgets.consumeNumInput:setText(curData.curConsumeNum)
    self.widgets.indateNumInput:setText(curData.curIndateNum)
  end
  self.widgets.uploadSwitch:setSelected(curData.curUpdown)
end

function WelfareSetFromView:SetConditionIdx(idx)
  self.widgets.conditionCtrl:setSelectedIndex(idx - 1)
  for i = 1, self.define.conditionTypeTbl.maxDefine do
    self.widgets["btn_con" .. i]:setSelected(i == idx)
  end
end

function WelfareSetFromView:SetPeriodIdx(idx)
  for i = 1, self.define.periodTypeTbl.maxDefine do
    self.widgets["btn_p" .. i]:setSelected(i == idx)
  end
end

function WelfareSetFromView:SetConsumeTypeIdx(idx)
  for i = 1, self.define.consumeTypeTbl.maxDefine do
    self.widgets["btn_consume" .. i]:setSelected(i == idx)
  end
end

function WelfareSetFromView:SetItem(itemid)
  self.widgets.IcoCtr:setSelectedIndex(1)
  self.currentitemId = itemid
  GetInst("NewDeveloperStoreInterface"):LoadingSetItemIcon(self.widgets.Ico, itemid)
  local name, desc = GetInst("NewDeveloperStoreInterface"):GetItemNameAndDesc(itemid)
  self.widgets.itemName:setText(name)
  self:SetDescription(desc)
  if self.widgets.btn_submit:isGrayed() then
    self.widgets.btn_submit:setGrayed(false)
    self.widgets.btn_submit:setTouchable(true)
  end
end

function WelfareSetFromView:SetDescription(desc)
  if not desc or desc == "" then
    desc = "#c646464" .. GetS(23184) .. "#n"
  end
  local srcLen = Utf8StringLen(desc)
  if 33 < srcLen then
    local tmpDesc = Utf8StringSub(desc, 33)
    local colorBPos = string.find(tmpDesc, "#c")
    if colorBPos then
      tmpDesc = Utf8StringSub(desc, 43)
      local colorEPos = string.find(tmpDesc, "#n")
      if colorEPos then
        if 43 < srcLen then
          desc = tmpDesc .. "..."
        else
          desc = tmpDesc
        end
      else
        desc = string.sub(desc, 0, colorBPos - 1) .. "..."
      end
    else
      desc = tmpDesc .. "..."
    end
  end
  self.widgets.itemDesc:setText(GenerateUBBStr(desc))
end
