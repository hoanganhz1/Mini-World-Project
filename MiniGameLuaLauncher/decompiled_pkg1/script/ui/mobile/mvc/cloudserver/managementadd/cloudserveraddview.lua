local CloudServerAddView = Class("CloudServerAddView", ClassList.UIBaseView)

function CloudServerAddView:Create(param)
  return ClassList.CloudServerAddView.new(param)
end

function CloudServerAddView:Init()
  self.empty = getglobal("CloudServerAddEmpty")
  self.playerListPanel = getglobal("CloudServerAddList")
  self.main = getglobal("CloudServerAdd")
  self.m_batchAddBtn = getglobal("CloudServerAddBatchAddBtn")
  self.m_batchAddBtnNormal = getglobal("CloudServerAddBatchAddBtnNormal")
end

function CloudServerAddView:SetSinglePlayerView(index, data)
  if data == nil then
    return
  end
  local playerView = self:GetChild("Entry" .. index, self.playerListPanel)
  local pic_icon = self:GetChild("BasicInfoHeadIcon", playerView)
  local text_name = self:GetChild("BasicInfoName", playerView)
  local text_uin = self:GetChild("BasicInfoUin", playerView)
  local text_online = self:GetChild("BasicInfoStatus", playerView)
  local pic_gender = self:GetChild("BasicInfoGenderIcon", playerView)
  pic_gender:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
  text_name:SetPoint("topleft", pic_icon:GetName(), "topright", 19, 9)
  text_uin:SetPoint("bottomleft", pic_icon:GetName(), "bottomright", 20, -4)
  local gender = data.gender or 0
  if gender == 1 then
    pic_gender:SetSize(21, 21)
    pic_gender:SetTexUV("icon_male")
  elseif gender == 2 then
    pic_gender:SetSize(18, 25)
    pic_gender:SetTexUV("icon_female")
  else
    pic_gender:SetSize(28, 10)
    pic_gender:SetTexUV("icon_sex")
  end
  pic_icon:SetTexture("ui/roleicons/1.png")
  text_name:SetText(data.name)
  text_uin:SetText(GetS(3070) .. data.uin)
  if data.is_online then
    text_online:SetText(GetS(4712))
  else
    text_online:SetText("\231\142\169\229\174\182\231\166\187\231\186\191")
  end
end

function CloudServerAddView:SetAllPlayerView(data, type)
  local title_text = self:GetChild("TitleText", self.main)
  local empty_text = self:GetChild("Txt", self.empty)
  if type == 1 then
    title_text:SetText(GetS(1195))
    empty_text:SetText(GetS(9581))
  elseif type == 2 then
    title_text:SetText(GetS(9582))
    empty_text:SetText(GetS(9691))
  end
  if data == nil or #data <= 0 then
    self.empty:Show()
    self.playerListPanel:Hide()
    self.m_batchAddBtn:Disable()
    self.m_batchAddBtnNormal:SetGray(true)
  else
    self.empty:Hide()
    self.playerListPanel:Show()
    self.m_batchAddBtn:Enable()
    self.m_batchAddBtnNormal:SetGray(false)
    local dataNum = #data
    for i = 1, self.define.listCount do
      local playerView = self:GetChild("Entry" .. i, self.playerListPanel)
      if i <= dataNum then
        playerView:Show()
        self:SetSinglePlayerView(i, data[i])
      else
        playerView:Hide()
      end
    end
    self:SetPlayerListViewLayout(dataNum)
  end
end

function CloudServerAddView:SetPlayerListViewLayout(num)
  local defalutHeight = self.define.playerSliderHeight
  local ui_panel = self:GetChild("Plane", self.playerListPanel)
  local allNum = self.define.listCount
  local height = 0
  for i = 1, allNum do
    local playerView = self:GetChild("Entry" .. i, self.playerListPanel)
    if i <= num then
      playerView:Show()
      height = self.define.playerViewHeight * (i - 1) + self.define.playerSliderOffset * (i - 1)
      playerView:SetPoint("topleft", ui_panel:GetName(), "topleft", 0, height)
    else
      playerView:Hide()
    end
  end
  if height > self.define.playerSliderHeight then
    ui_panel:SetHeight(height + self.define.playerViewHeight + self.define.playerSliderOffset)
  else
    ui_panel:SetHeight(self.define.playerSliderHeight)
  end
end

function CloudServerAddView:SetPlayerSelected(index, lastIndex)
  local lastCheck = self:GetChild("Entry" .. lastIndex .. "BasicInfoChecked", self.playerListPanel)
  local check = self:GetChild("Entry" .. index .. "BasicInfoChecked", self.playerListPanel)
  lastCheck:Hide()
  check:Show()
end
