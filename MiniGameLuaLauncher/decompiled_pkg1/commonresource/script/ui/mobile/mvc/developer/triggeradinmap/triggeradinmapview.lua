local TriggerAdInMapView = Class("TriggerAdInMapView", ClassList.UIBaseView)

function TriggerAdInMapView:Create(param)
  return ClassList.TriggerAdInMapView.new(param)
end

function TriggerAdInMapView:Init()
  self.m_textTime = self:GetChild("Time", self.root)
  self.m_textDesc = self:GetChild("Desc", self.root)
  self.m_btnOk = self:GetChild("OkBtn", self.root)
  self.m_okKeypic = self:GetChild("KeyPic", self.m_btnOk)
  self.m_okKeytxt = self:GetChild("KeyY", self.m_btnOk)
  self.m_okName = self:GetChild("Name", self.m_btnOk)
  self.m_btnCancel = self:GetChild("CancelBtn", self.root)
end

function TriggerAdInMapView:RefreshUI(timeVal, adName, timeSwitchOn)
  local isPc = GetClientInfo():isPC() or false
  if not isPc then
    self.m_okKeypic:Hide()
    self.m_okKeytxt:Hide()
    self.m_okName:SetPoint("center", self.m_btnOk:GetName(), "center", 0, 0)
  end
  self.m_textDesc:SetText(GetS(32001, adName), 224, 220, 202)
  self:updateTimeText(timeVal)
  if not timeSwitchOn then
    self.m_textTime:Hide()
  else
    self.m_textTime:Show()
  end
end

function TriggerAdInMapView:updateTimeText(timeVal)
  if timeVal then
    if timeVal < 0 then
      timeVal = 0
    end
    self.m_textTime:SetText("(" .. tostring(timeVal) .. "s)")
  end
end
