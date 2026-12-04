local AREngineSkinView = {
  bgDefaultPath = "ui/mobile/texture0/bigtex/dtxx_beijingtu.png",
  bgConfigPath = "ui/mobile/texture0/bigtex/%s.png"
}
_G.AREngineSkinView = AREngineSkinView
ClassesCache:insertSuperClass(AREngineSkinView, AbsAREngineModelTestingView)

function AREngineSkinView:setActingSkinModel(nModelID)
  local udActorBody = AbsAREngine:getSkinActorBody(nModelID)
  self:attachUIModelView("ARTestFrameModelView", udActorBody)
  if GetClientInfo():isPC() then
    local skinDef = RoleSkinCsv:get(nModelID)
    local bgPath = self.bgDefaultPath
    if skinDef and skinDef.BackgroundPic ~= "" then
      bgPath = string.format(self.bgConfigPath, skinDef.BackgroundPic)
    end
  end
end

function AREngineSkinView:firstTimeToShow()
  local DefMgr = _G.DefMgr
  local getglobal = getglobal
  local nSkinCount = RoleSkinCsv:getNum()
  if nSkinCount <= 0 then
    return
  end
  UIFrameMgr:CreateFrameList("Button", "ARTestFrameSkinChoicesFrameSkinBtn", "TemplateARSkinBtn", self.m_szUIRootFrameName, nSkinCount)
  for i = 1, nSkinCount do
    local udSkinDef = RoleSkinCsv:getByIndex(i - 1)
    local uiModelBtn = getglobal("ARTestFrameSkinChoicesFrameSkinBtn" .. i)
    if udSkinDef and uiModelBtn then
      uiModelBtn:SetText(udSkinDef.Name)
      uiModelBtn:SetClientID(udSkinDef.ID)
      local udActorBody = GetClientInfo():isPC() and AbsAREngine:getSkinActorBody(udSkinDef.ID)
    end
  end
  self.m_clsLayoutManager = LayoutManagerFactory:newRelativeOffsetGridLayoutManager():setOffsetX(0):setOffsetY(0):setMarginX(-4):setMarginY(4):setFromRightToLeft():setVertical():setPoint("topright"):setRelativeTo(self.m_szUIRootFrameName):setRelativePoint("topright"):addIrregularUI("ARTestFrameAvatarBtn"):addIrregularUI("ARTestFrameSkinChooseBtn"):addRegularUIFromTo("ARTestFrameSkinChoicesFrameSkinBtn", 1, 1):addIrregularUI("ARTestFrameModelTestingBtn"):addRegularUIFromTo("ARTestFrameSkinChoicesFrameSkinBtn", 2, nSkinCount)
end
