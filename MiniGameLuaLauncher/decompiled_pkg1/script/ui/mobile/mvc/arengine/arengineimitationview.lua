local AREngineImitationView = {}
_G.AREngineImitationView = AREngineImitationView
ClassesCache:insertSuperClass(AREngineImitationView, AbsAREngineModelTestingView)

function AREngineImitationView:show()
  self:superShow()
  getglobal("ARTestFrameAvatarBtn"):Hide()
end

function AREngineImitationView:hide()
  getglobal("ARTestFrameAvatarBtn"):Show()
  self:getRootFrame():Hide()
end

function AREngineImitationView:firstTimeToShow()
  local DefMgr = _G.DefMgr
  local getglobal = getglobal
  local nSkinCount = RoleSkinCsv:getNum()
  if nSkinCount <= 0 then
    return
  end
  UIFrameMgr:CreateFrameList("Button", "ARTestFrameAppearanceImitatedSkinChoicesFrameSkinBtn", "TemplateARAppearanceImitatedSkinBtn", "ARTestFrameAppearanceImitatedSkinChoicesFrame", nSkinCount)
  for i = 1, nSkinCount do
    local udSkinDef = RoleSkinCsv:getByIndex(i - 1)
    local uiModelBtn = getglobal("ARTestFrameAppearanceImitatedSkinChoicesFrameSkinBtn" .. i)
    if udSkinDef and uiModelBtn then
      uiModelBtn:SetText(udSkinDef.Name)
      uiModelBtn:SetClientID(udSkinDef.ID)
    end
  end
  self.m_clsLayoutManager = LayoutManagerFactory:newRelativeOffsetGridLayoutManager():setOffsetX(0):setOffsetY(0):setMarginX(-4):setMarginY(4):setFromRightToLeft():setVertical():setPoint("topright"):setRelativeTo("ARTestFrameAppearanceImitatedSkinChoicesFrame"):setRelativePoint("topright"):addRegularUIFromTo("ARTestFrameAppearanceImitatedSkinChoicesFrameSkinBtn", 1, 3):addIrregularUI("ARTestFrameModelTestingBtn"):addRegularUIFromTo("ARTestFrameAppearanceImitatedSkinChoicesFrameSkinBtn", 4, 6):addIrregularUI("ARTestFrameAppearanceImitatedSkinChooseBtn"):addRegularUIFromTo("ARTestFrameAppearanceImitatedSkinChoicesFrameSkinBtn", 7, nSkinCount)
end
