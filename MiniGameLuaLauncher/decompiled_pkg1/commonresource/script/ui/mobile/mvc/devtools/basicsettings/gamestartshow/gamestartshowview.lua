local GameStartShowView = Class("GameStartShowView", ClassList.UIBaseView)

function GameStartShowView:Create(param)
  return ClassList.GameStartShowView.new(param)
end

function GameStartShowView:Reset(page, data)
  if data == nil then
    return
  end
  local path = SnapshotForGame:getSnapshotPath(data.imageIndex)
  local modify = SnapshotForGame:IsLocalFileModify(data.imageIndex)
  getglobal("GameStartShowMapIntroduceContent"):resetOffsetPos()
  local actualPage = page - 1
  if data.textState == true and data.imageState == true then
    self.OnlyImage:Hide()
    self.OnlyArticle:Hide()
    self.ImageAndArticle:Show()
    self.PlaneFrame:SetHeight(700)
    local picObj = self:GetChild("Pic", self.ImageAndArticle)
    if picObj and not modify then
      picObj:SetTexture(path)
    end
    local txtObj = self:GetChild("Text", self.ImageAndArticle)
    local txt = GetEditorLangShowText(data.textContent, LangEnum.MapRuleStartIntroducePrefix .. page)
    local transIntro = TranslateMgr:getGameIntroTranslate(actualPage, txt)
    if transIntro then
      txt = transIntro
    end
    if txtObj then
      txtObj:SetText(txt or "")
    end
  elseif data.textState == true and data.imageState == false then
    self.OnlyImage:Hide()
    self.OnlyArticle:Show()
    self.ImageAndArticle:Hide()
    self.PlaneFrame:SetHeight(500)
    local txtObj = self:GetChild("Text", self.OnlyArticle)
    local txt = GetEditorLangShowText(data.textContent, LangEnum.MapRuleStartIntroducePrefix .. page)
    local transIntro = TranslateMgr:getGameIntroTranslate(actualPage, txt)
    if transIntro then
      txt = transIntro
    end
    if txtObj then
      txtObj:SetText(txt or "")
    end
  elseif data.textState == false and data.imageState == true then
    self.OnlyImage:Show()
    self.OnlyArticle:Hide()
    self.ImageAndArticle:Hide()
    self.PlaneFrame:SetHeight(471)
    local texObj = self:GetChild("Tex", self.OnlyImage)
    if texObj and not modify then
      texObj:SetTexture(path)
    end
  end
end

function GameStartShowView:SetPage(page, total)
  local pageObj = getglobal("GameStartShowMapIntroducePage")
  if pageObj ~= nil then
    local indexObj = self:GetChild("Index", pageObj)
    if indexObj then
      indexObj:SetText(page)
    end
    local totalObj = self:GetChild("Num", pageObj)
    if totalObj and total then
      totalObj:SetText("/" .. total)
    end
  end
end

function GameStartShowView:InitIntroText()
  getglobal("GameStartShowMapIntroducePage"):SetBlendAlpha(0.8)
  getglobal("GameStartShowMapIntroduceTitleName"):SetText("[ " .. GetS(34112) .. " ]")
  getglobal("GameStartShowMapIntroduceTitleLine"):SetWidth(400)
end

function GameStartShowView:Init(param)
  self.PlaneFrame = getglobal("GameStartShowMapIntroduceContentPlane")
  self.OnlyImage = getglobal("GameStartShowMapIntroduceContentOnlyImage")
  self.OnlyArticle = getglobal("GameStartShowMapIntroduceContentOnlyArticle")
  self.ImageAndArticle = getglobal("GameStartShowMapIntroduceContentImageAndArticle")
  self:InitIntroText()
end
