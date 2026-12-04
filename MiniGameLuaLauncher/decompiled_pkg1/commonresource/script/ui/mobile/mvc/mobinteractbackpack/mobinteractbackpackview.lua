local MobInteractBackpackView = Class("MobInteractBackpackView", ClassList.UIBaseView)

function MobInteractBackpackView:Create(param)
  return ClassList.MobInteractBackpackView.new(param)
end

function MobInteractBackpackView:Init()
  self.ownerGrids = {}
  for i = 1, 5 do
    for j = 1, 6 do
      local index = 6 * (i - 1) + j
      local grid = getglobal("MobInteractBackpackOwnerPackGrid" .. index)
      grid:SetPoint("topleft", "MobInteractBackpackOwnerPackBkg1", "topleft", (j - 1) * 83 + 9, (i - 1) * 83 + 8)
      table.insert(self.ownerGrids, grid)
    end
  end
  self.mobGrids = {}
  for i = 1, 5 do
    for j = 1, 6 do
      local index = 6 * (i - 1) + j
      local grid = getglobal("MobInteractBackpackMobPackGrid" .. index)
      grid:SetPoint("topleft", "MobInteractBackpackMobPack", "topleft", (j - 1) * 83 + 9, (i - 1) * 83 + 8)
      table.insert(self.mobGrids, grid)
    end
  end
  self.shortCut = {}
  for i = 1, 8 do
    local grid = getglobal("MobInteractBackpackShortcutGrid" .. i)
    grid:SetPoint("topleft", "MobInteractBackpackShortcut", "topleft", (i - 1) * 104 + 117, 8)
    table.insert(self.shortCut, grid)
  end
  self.CategoryFrame = getglobal("MobInteractBackpackCategoryFrame")
  assert(self.CategoryFrame, "MobInteractBackpackCategoryFrame")
  self.CategoryBtns = {}
  for i = 1, 5 do
    local btn = getglobal("MobInteractBackpackCategoryFrameType" .. i)
    assert(btn, "MobInteractBackpackCategoryFrameType")
    table.insert(self.CategoryBtns, btn)
  end
  self.btnArrow = getglobal("MobInteractBackpackCategoryBtnArrow")
  self.CategoryBtnName = getglobal("MobInteractBackpackCategoryBtnName")
  self.MobTitle = getglobal("MobInteractBackpackMobPackMobTitle")
  self.MobBkg = getglobal("MobInteractBackpackMobPackBkg")
end
