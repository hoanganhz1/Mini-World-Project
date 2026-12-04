local WelfareSetFromModel = Class("WelfareSetFromModel", ClassList.UIBaseModel)

function WelfareSetFromModel:Create(param)
  return ClassList.WelfareSetFromModel.new(param)
end

function WelfareSetFromModel:Init(param)
  self.super:Init(param)
  self.data.curItemId = nil
  self.data.curRewardNum = 1
  self.data.curConditionType = self.define.conditionTypeTbl.login
  self.data.curLoginPeriod = self.define.periodTypeTbl.hour
  self.data.curConsumeType = self.define.consumeTypeTbl.money
  self.data.curConsumeNum = 100
  self.data.curIndateNum = 7
  self.data.curUpdown = true
end

function WelfareSetFromModel:InitData()
  self:TransSvrDataToOpData()
end

function WelfareSetFromModel:TransSvrDataToOpData()
  local inParam = self.data.incomingParam or {}
  if inParam.para then
    local para = inParam.para
    self.data.curItemId = para.item_id
    self.data.curRewardNum = para.item_num
    self.data.curConditionType = self.define.conditionTypeTbl.login
    self.data.curLoginPeriod = self.define.periodTypeTbl.hour
    if para.ctype >= self.define.ctypeTbl.ct_login_hour and para.ctype <= self.define.ctypeTbl.ct_login_month then
      self.data.curConditionType = self.define.conditionTypeTbl.login
      self.data.curLoginPeriod = para.ctype - self.define.ctypeTbl.ct_login_hour + 1
    elseif para.ctype >= self.define.ctypeTbl.ct_consume_money and para.ctype <= self.define.ctypeTbl.ct_consume_minidian then
      self.data.curConditionType = self.define.conditionTypeTbl.consume
      self.data.curConsumeType = para.ctype - self.define.ctypeTbl.ct_consume_money + 1
      self.data.curConsumeNum = para.cost_num
      self.data.curIndateNum = para.limit_day
    elseif para.ctype == self.define.ctypeTbl.ct_new_player_welfare then
      self.data.curConditionType = self.define.conditionTypeTbl.new_player_welfare
    elseif para.ctype >= self.define.ctypeTbl.ct_evaluate_map and para.ctype <= self.define.ctypeTbl.ct_collect_map then
      self.data.curConditionType = para.ctype - self.define.ctypeTbl.ct_login_month + 1
    end
  else
    self.data.curItemId = nil
    self.data.curRewardNum = 1
    self.data.curConditionType = self.define.conditionTypeTbl.login
    self.data.curLoginPeriod = self.define.periodTypeTbl.hour
    self.data.curConsumeType = self.define.consumeTypeTbl.money
    self.data.curConsumeNum = 100
    self.data.curIndateNum = 7
    self.data.curUpdown = true
  end
end

function WelfareSetFromModel:TransOpDataToSvrData()
  local svrData = {}
  svrData.item_id = self.data.curItemId
  svrData.item_num = self.data.curRewardNum
  svrData.ctype = self.define.ctypeTbl.ct_login_hour
  if self.data.curConditionType == self.define.conditionTypeTbl.login then
    svrData.ctype = self.define.ctypeTbl.ct_login_hour + self.data.curLoginPeriod - 1
  elseif self.data.curConditionType == self.define.conditionTypeTbl.consume then
    svrData.ctype = self.define.ctypeTbl.ct_consume_money + self.data.curConsumeType - 1
    svrData.cost_num = self.data.curConsumeNum
    svrData.limit_stime = getServerNow()
    svrData.limit_day = self.data.curIndateNum
  elseif self.data.curConditionType == self.define.conditionTypeTbl.new_player_welfare then
    svrData.ctype = self.define.ctypeTbl.ct_new_player_welfare
  elseif self.data.curConditionType >= self.define.conditionTypeTbl.evaluate_map and self.data.curConditionType <= self.define.conditionTypeTbl.collect_map then
    svrData.ctype = self.define.ctypeTbl.ct_evaluate_map + self.data.curConditionType - self.define.conditionTypeTbl.evaluate_map
  end
  svrData.open = self.data.curUpdown and 1 or 2
  return svrData
end

function WelfareSetFromModel:IsAdd()
  if self.data.incomingParam and self.data.incomingParam.para then
    return false
  end
  return true
end

function WelfareSetFromModel:GetPara()
  if self.data.incomingParam then
    return self.data.incomingParam.para
  else
    return nil
  end
end

function WelfareSetFromModel:GetIsUpLoad()
  return self.data.incomingParam.isUpload
end

function WelfareSetFromModel:GetStoreType()
  return self.data.incomingParam.Storetype
end

function WelfareSetFromModel:GetMapid()
  return self.data.incomingParam.mapid
end

function WelfareSetFromModel:GetAuthorUin()
  return self.data.incomingParam.authorUin
end
