local AREngineMonsterView = {}
_G.AREngineMonsterView = AREngineMonsterView
ClassesCache:insertSuperClass(AREngineMonsterView, AbsAREngineModelTestingView)

function AREngineMonsterView:setActingMonsterModel(nMonsterId)
  local udActorBody = AbsAREngine:getMonsterActorBody(nMonsterId)
  self:attachUIModelView("ARTestFrameModelView", udActorBody)
end

function AREngineMonsterView:firstTimeToShow()
  local DefMgr = _G.DefMgr
  local getglobal = getglobal
  local nMonsterCount = MonsterCsv:getNum()
  if nMonsterCount <= 0 then
    return
  end
  local aIndexList = {}
  for i = 1, nMonsterCount do
    local udMonsterDef = MonsterCsv:getByIndex(i - 1)
    if udMonsterDef and udMonsterDef.Key ~= "" and udMonsterDef.Name ~= "" and udMonsterDef.Name ~= "\229\164\135\231\148\168ID" and udMonsterDef.Name ~= "\229\149\134\228\186\186\229\164\135\231\148\168" and udMonsterDef.Name ~= "4200~4500\228\184\186\229\174\160\231\137\169\229\164\135\231\148\168ID" and udMonsterDef.Name ~= "\231\166\143\231\144\131" and (udMonsterDef.Type == 0 or udMonsterDef.Type == 2 or udMonsterDef.Type == 5 or udMonsterDef.Type == 7) then
      print("firstTimeToShowMonsterChoicesFrame(): udMonsterDef.Name = ", udMonsterDef.Name)
      aIndexList[#aIndexList + 1] = i
    end
  end
  local nMonsterCount = #aIndexList
  if nMonsterCount <= 0 then
    return
  end
  UIFrameMgr:CreateFrameList("Button", "ARTestFrameMonsterChoicesFrameMonsterBtn", "TemplateARMonsterBtn", self.m_szUIRootFrameName, nMonsterCount)
  for i = 1, nMonsterCount do
    local udMonsterDef = MonsterCsv:getByIndex(aIndexList[i] - 1)
    local uiModelBtn = getglobal("ARTestFrameMonsterChoicesFrameMonsterBtn" .. i)
    if udMonsterDef and uiModelBtn then
      uiModelBtn:SetText(udMonsterDef.Name)
      uiModelBtn:SetClientID(udMonsterDef.ID)
    end
  end
  self.m_clsLayoutManager = LayoutManagerFactory:newRelativeOffsetGridLayoutManager():setOffsetX(0):setOffsetY(0):setMarginX(-4):setMarginY(4):setFromRightToLeft():setVertical():setPoint("topright"):setRelativeTo(self.m_szUIRootFrameName):setRelativePoint("topright"):addIrregularUI("ARTestFrameAvatarBtn"):addRegularUIFromTo("ARTestFrameMonsterChoicesFrameMonsterBtn", 1, 2):addIrregularUI("ARTestFrameModelTestingBtn"):addIrregularUI("ARTestFrameMonsterChooseBtn"):addRegularUIFromTo("ARTestFrameMonsterChoicesFrameMonsterBtn", 3, nMonsterCount)
end
