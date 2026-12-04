local AREngineRoleView = {}
_G.AREngineRoleView = AREngineRoleView
ClassesCache:insertSuperClass(AREngineRoleView, AbsAREngineModelTestingView)

function AREngineRoleView:setActingRoleModel(nRoleId)
  local udActorBody = AbsAREngine:getRoleActorBody(nRoleId)
  self:attachUIModelView("ARTestFrameModelView", udActorBody)
end

function AREngineRoleView:firstTimeToShow()
  local DefMgr = _G.DefMgr
  local getglobal = getglobal
  local roleIdList = {
    1,
    2,
    8,
    7,
    6,
    4,
    9,
    10,
    5,
    3
  }
  local nRoleCount = #roleIdList
  if nRoleCount <= 0 then
    return
  end
  UIFrameMgr:CreateFrameList("Button", "ARTestFrameRoleChoicesFrameRoleBtn", "TemplateARRoleBtn", self.m_szUIRootFrameName, nRoleCount)
  for i = 1, nRoleCount do
    local udRoleDef = DefMgr:getRoleDef(roleIdList[i], 1)
    local uiModelBtn = getglobal("ARTestFrameRoleChoicesFrameRoleBtn" .. i)
    if udRoleDef and uiModelBtn then
      uiModelBtn:SetText(udRoleDef.Name)
      uiModelBtn:SetClientID(roleIdList[i] - 1)
      local udActorBody = GetClientInfo():isPC() and AbsAREngine:getRoleActorBody(roleIdList[i] - 1)
    end
  end
  self.m_clsLayoutManager = LayoutManagerFactory:newRelativeOffsetGridLayoutManager():setOffsetX(0):setOffsetY(0):setMarginX(-4):setMarginY(4):setFromRightToLeft():setVertical():setPoint("topright"):setRelativeTo(self.m_szUIRootFrameName):setRelativePoint("topright"):addIrregularUI("ARTestFrameAvatarBtn"):addRegularUIFromTo("ARTestFrameRoleChoicesFrameRoleBtn", 1, 1):addIrregularUI("ARTestFrameRoleChooseBtn"):addIrregularUI("ARTestFrameModelTestingBtn"):addRegularUIFromTo("ARTestFrameRoleChoicesFrameRoleBtn", 2, nRoleCount)
end
