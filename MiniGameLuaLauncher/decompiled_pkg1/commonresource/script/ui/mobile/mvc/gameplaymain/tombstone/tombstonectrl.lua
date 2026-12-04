local TombStoneCtrl = Class("TombStoneCtrl", ClassList.UIBaseCtrl)

function TombStoneCtrl:Create(param)
  return ClassList.TombStoneCtrl.new(param)
end

function TombStoneCtrl:Init(param)
end

function TombStoneCtrl:Start()
end

function TombStoneCtrl:Refresh()
  if not OpenContainer then
    print("TombStoneCtrl:Refresh Container is NULL")
    return
  end
  local canEditFlag = OpenContainer:getEditFlag()
  canEditFlag = false
  self.view:ShowTitleFrameByType(canEditFlag)
  local curTitle = OpenContainer:getTombStoneTitle()
  if type(curTitle) == "string" then
    if curTitle == "" then
      if not canEditFlag then
        self.view:SetEditTitleContent(GetS(35050))
      end
    else
      self.view:SetEditTitleContent(curTitle)
    end
  end
  local hasLootItem = OpenContainer:getMobGiftNum()
  if hasLootItem == 0 then
    self.view:ShowOrHideEmptyBg(true)
  else
    self.view:ShowOrHideEmptyBg(false)
    local curContent = OpenContainer:getTombStoneContent()
    if type(curContent) == "string" then
      if curContent == "" then
        self:CreateTombStoneContent()
      else
        local b_pos, e_pos = string.find(curContent, "||")
        if b_pos then
          local content1 = string.sub(curContent, 1, b_pos - 1)
          local content2 = string.sub(curContent, e_pos + 1)
          self.view:SetContent1(content1)
          self.view:SetContent2(content2)
        end
      end
    end
  end
  self.view:UpdateShowUI(self.model:GetIncomingParam().bid)
end

function TombStoneCtrl:Reset()
  self.view:SetEditTitleContent("")
  self.view:SetContent1("")
  self.view:SetContent2("")
end

function TombStoneCtrl:Close_OnClick()
  GetInst("UIManager"):Close("TombStone")
end

function TombStoneCtrl:Save_OnClick()
  local title_str = self.view:GetEditTitleContent()
  OpenContainer:setTombStoneTitle(title_str)
  GetInst("UIManager"):Close("TombStone")
end

function TombStoneCtrl:CreateTombStoneContent()
  local content1, content2 = GetTombStoneContent()
  self.view:SetContent1(content1)
  self.view:SetContent2(content2)
end
