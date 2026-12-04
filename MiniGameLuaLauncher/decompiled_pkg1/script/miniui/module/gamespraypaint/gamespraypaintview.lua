local GameSprayPaintView = Class("GameSprayPaintView", ClassList.UIBaseView)

function GameSprayPaintView:Create(param)
  return ClassList.GameSprayPaintView.new(param)
end

function GameSprayPaintView:Init(param)
end

function GameSprayPaintView:UpdateView(data)
  local title = self.root:getChild("titleBg"):getChild("title")
  title:setText(GetS(30611))
  local desc = self.root:getChild("desc")
  desc:setText(GetS(30620))
  local desc2 = self.root:getChild("desc2")
  desc2:setText(GetS(30621))
  local okBtnTitle = self.root:getChild("okBtn"):getChild("title")
  okBtnTitle:setText(GetS(4012))
end

function GameSprayPaintView:UpdatePaintItem(obj, itemdata, callback, isCurSelect)
  local item = tolua.cast(obj, "miniui.GButton")
  local btn = item:getChild("btn")
  if btn.bindKey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, btn.bindKey)
  end
  btn.bindKey = GetInst("MiniUIEventDispatcher"):addEventListener(btn, UIEventType_Click, function(obj, context)
    if callback then
      callback()
    end
  end)
  local bg = item:getChild("bg")
  local icon = item:getChild("icon")
  local txt_time = item:getChild("txt_time")
  if not itemdata or not itemdata.quality then
    bg:setIcon("ui/mobile/texture0/bigtex/img_icon_man.png")
    icon:setIcon("ui/mobile/texture0/bigtex/icon_add_upload.png")
    icon:setY(66)
    return
  end
  local qualityTbl = {
    "ui/mobile/texture0/bigtex/board_wall_grey.png",
    "ui/mobile/texture0/bigtex/board_wall_bule.png",
    "ui/mobile/texture0/bigtex/board_wall_purple.png",
    "ui/mobile/texture0/bigtex/board_wall_orange.png"
  }
  bg:setIcon(qualityTbl[itemdata.quality])
  icon:setIcon("items/" .. itemdata.photo .. ".png")
  icon:setY(55)
  local selIcon = item:getChild("sel_icon")
  selIcon:setVisible(false)
  local experienceLimit = item:getChild("ExperienceLimit")
  if itemdata.ownedTime and itemdata.ownedTime == -1 then
    experienceLimit:setVisible(false)
    txt_time:setVisible(false)
  else
    experienceLimit:setVisible(true)
    txt_time:setVisible(true)
    local time = itemdata.ownedTime - AccountManager:getSvrTime()
    local day, hour, min = GetDayTime(time)
    if day == 0 and (0 < hour or 0 < min) then
      day = 1
    end
    txt_time:setText(GetS(4086) .. day .. " " .. GetS(4087))
  end
  if isCurSelect then
    experienceLimit:setVisible(false)
    txt_time:setVisible(false)
  end
end

function GameSprayPaintView:UpdateListItemCheck(idx, smallIdx)
  local paintlist = self.root:getChild("list")
  local items = paintlist:getChildren()
  for i, v in ipairs(items or {}) do
    local obj = tolua.cast(v, "miniui.GButton")
    local selIcon = obj:getChild("sel_icon")
    if idx and idx + 1 == i then
      selIcon:setVisible(true)
    else
      selIcon:setVisible(false)
    end
  end
  local historylist = self.root:getChild("history_list")
  local historyItems = historylist:getChildren()
  for i, v in ipairs(historyItems or {}) do
    local sel_item = tolua.cast(v, "miniui.GButton")
    local item = sel_item:getChild("item")
    local selIcon = item:getChild("sel_icon")
    if smallIdx == i then
      selIcon:setVisible(true)
    else
      selIcon:setVisible(false)
    end
  end
end

function GameSprayPaintView:updatePartItem(obj, data, bSelected, callBack)
  local item = tolua.cast(obj, "miniui.GButton")
  local btn = item:getChild("btn")
  if btn.bindKey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, btn.bindKey)
  end
  btn.bindKey = GetInst("MiniUIEventDispatcher"):addEventListener(btn, UIEventType_Click, function(obj, context)
    if callBack then
      callBack()
    end
  end)
  local selBg = item:getChild("Bkg")
  if bSelected then
    selBg:setVisible(true)
  else
    selBg:setVisible(false)
  end
  local text = tolua.cast(item:getChild("Text"), "miniui.GBasicTextField")
  text:setText(data.name)
end

return GameSprayPaintView
