local CloudServerDilatationView = Class("CloudServerDilatationView", ClassList.UIBaseView)

function CloudServerDilatationView:Create(param)
  return ClassList.CloudServerDilatationView.new(param)
end

function CloudServerDilatationView:Init()
  self.listPanel = getglobal("CloudServerDilatationOptionPanel")
  self.bottomPanel = getglobal("CloudServerDilatationBottomFrame")
  self.coinPanel = getglobal("CloudServerDilatationMiniCoin")
end

function CloudServerDilatationView:SetOptionData(index, data, selected)
  if data == nil then
    return
  end
  local ui_option = self:GetChild("Btn" .. index, self.listPanel)
  local ui_pic = self:GetChild("Icon", ui_option)
  local ui_num = self:GetChild("Num", ui_option)
  local ui_check = self:GetChild("Checked", ui_option)
  local ui_price = self:GetChild("Num", self.bottomPanel)
  ui_pic:SetTexture(data.icon)
  ui_num:SetText(data.size)
  ui_price:SetText(data.price)
  if selected then
    ui_check:Show()
  else
    ui_check:Hide()
  end
end

function CloudServerDilatationView:SetOptionListState(num)
  if num <= 0 or num == nil then
    self.listPanel:Hide()
  end
  local ui_plane = self:GetChild("Plane", self.listPanel)
  for i = 1, self.define.optionNum do
    local ui_option = self:GetChild("Btn" .. i, self.listPanel)
    if i <= num then
      ui_option:Show()
    else
      ui_option:Hide()
    end
    local offsetX = 0
    local offsetY = self.define.optionOffsetY
    offsetX = (i - 1) * (self.define.optionWidth + self.define.optionOffsetX)
    ui_option:SetPoint("topleft", ui_plane:GetName(), "topleft", offsetX, offsetY)
  end
  local width = num * (self.define.optionWidth + self.define.optionOffsetX)
  if width < 745 then
    width = 745
  end
  ui_plane:SetWidth(width)
end

function CloudServerDilatationView:ShowOptionList(selectIndex, param)
  if param == nil then
    return
  end
  local num = #param
  self:SetOptionListState(num)
  for k, v in pairs(param) do
    local selected = false
    if selectIndex == k then
      selected = true
    end
    self:SetOptionData(k, v, selected)
  end
end

function CloudServerDilatationView:SetSelectOptionInfo(index, lastIndex, data)
  if index <= 0 or index == nil then
    return
  end
  local ui_check = self:GetChild("Btn" .. index .. "Checked", self.listPanel)
  local ui_lastCheck = self:GetChild("Btn" .. lastIndex .. "Checked", self.listPanel)
  local ui_price = self:GetChild("Num", self.bottomPanel)
  ui_price:SetText(data.price)
  ui_check:Show()
  ui_lastCheck:Hide()
end

function CloudServerDilatationView:SetSelfCoinNum(num)
  local ui_num = self:GetChild("Num", self.coinPanel)
  ui_num:SetText(num)
end
