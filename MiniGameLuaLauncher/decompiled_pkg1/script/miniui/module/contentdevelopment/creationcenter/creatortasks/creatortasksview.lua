local CreatorTasksView = Class("CreatorTasksView", ClassList.UIBaseView)

function CreatorTasksView:Create(param)
  return ClassList.CreatorTasksView.new(param)
end

function CreatorTasksView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function CreatorTasksView:InitView(creatorInfo)
  if not creatorInfo.isCreator then
    self.widgets.taskInfoCtrl:setSelectedIndex(0)
    self.widgets.taskModeCtrl:setSelectedIndex(0)
  else
    self.widgets.taskInfoCtrl:setSelectedIndex(1)
    self.widgets.taskModeCtrl:setSelectedIndex(1)
  end
end

function CreatorTasksView:InitHeadInfo(uin, info)
  GetInst("CreationCenterInterface"):SetHeadIcon(self.widgets.headIcon, self.widgets.headBord, uin)
  self.widgets.userName:setText(info.NickName)
end

function CreatorTasksView:InitNewInfo(info, taskInfoData)
  local btnCtrl = self.widgets.newGiftBtn:getController("btn_controller")
  btnCtrl:setSelectedIndex(0)
  self.widgets.newGiftBtn:getController("gifttype_ctrl"):setSelectedIndex(1)
  local newBar = self.widgets.newTaskBar
  local fCnt = 0
  for idx, infoData in ipairs(taskInfoData) do
    local item = newBar:getChild("item" .. idx)
    item:getChild("text"):setText(GetS(70006) .. idx)
    if infoData.info.status == 2 then
      fCnt = fCnt + 1
      local tItem = newBar:getChild("item" .. fCnt)
      tItem:getController("item_controller"):setSelectedIndex(1)
    end
  end
  if 0 < fCnt then
    newBar:getChild("start"):getController("ptCtr"):setSelectedIndex(1)
  end
  if idx == #taskInfoData then
    newBar:getChild("end"):getController("ptCtr"):setSelectedIndex(1)
  end
  if fCnt == #taskInfoData then
    btnCtrl:setSelectedIndex(1)
  end
  local pcs = fCnt / #taskInfoData
  newBar:setValue(pcs * 100)
end

function CreatorTasksView:InitCreatorInfo(info, wkGiftData)
  local dayStr = GetS(6660207, info.dayNum)
  local ctStr = string.format("[color=#2A583D]%s[/color]/%s", info.curScore, info.lvlScore)
  self.widgets.lvlLbl:setText(GetS(6660208) .. info.curLvl)
  self.widgets.dayLbl:setText(dayStr)
  self.widgets.creativeVal:setText(ctStr)
  self.widgets.laskwkLbl:setText("+" .. info.addScore)
  local pcs = info.curScore / info.lvlScore
  self.widgets.creativeValBar:setValue(pcs * 100)
  local giftBar = self.widgets.giftBar
  local item1 = giftBar:getChild("item1")
  local item2 = giftBar:getChild("item2")
  local item3 = giftBar:getChild("item3")
  local wkGift1Btn = giftBar:getChild("wkGift1Btn")
  local wkGift2Btn = giftBar:getChild("wkGift2Btn")
  wkGift1Btn:setTouchable(false)
  wkGift2Btn:setTouchable(false)
  local target1 = 0
  local target2 = 0
  if wkGiftData[1] then
    target1 = wkGiftData[1].data.target
  end
  if wkGiftData[2] then
    target2 = wkGiftData[2].data.target
  end
  item2:getChild("text"):setText(target1)
  item3:getChild("text"):setText(target2)
  self.widgets.curWkActVal:setText(wkGiftData.exchange_num or 0)
  if wkGiftData.exchange_num then
    if 0 < target1 then
      local px = giftBar:getWidth() * target1 / target2
      item2:setX(px - 20)
    end
    if 0 < target2 then
      local pcs = wkGiftData.exchange_num / target2
      giftBar:setValue(pcs * 100)
    end
    if 0 < wkGiftData.exchange_num then
      item1:getController("item_ctrl"):setSelectedIndex(1)
    end
    if target1 <= wkGiftData.exchange_num then
      item2:getController("item_ctrl"):setSelectedIndex(1)
      if wkGiftData[1].info.status == 0 then
        wkGift1Btn:getController("btn_controller"):setSelectedIndex(0)
      elseif wkGiftData[1].info.status == 1 then
        wkGift1Btn:getController("btn_controller"):setSelectedIndex(1)
        wkGift1Btn:setTouchable(true)
      elseif wkGiftData[1].info.status == 2 then
        wkGift1Btn:getController("btn_controller"):setSelectedIndex(2)
      end
    end
    if target2 <= wkGiftData.exchange_num then
      item3:getController("item_ctrl"):setSelectedIndex(1)
      if wkGiftData[2].info.status == 0 then
        wkGift2Btn:getController("btn_controller"):setSelectedIndex(0)
      elseif wkGiftData[2].info.status == 1 then
        wkGift2Btn:getController("btn_controller"):setSelectedIndex(1)
        wkGift2Btn:setTouchable(true)
      elseif wkGiftData[2].info.status == 2 then
        wkGift2Btn:getController("btn_controller"):setSelectedIndex(2)
      end
    end
  end
end

function CreatorTasksView:InitNewTaskItem(itemObj, data, isFinish)
  local taskCtrl = itemObj:getController("task_controller")
  if data.info.event == 51 then
    if not isFinish then
      taskCtrl:setSelectedIndex(4)
    elseif data.info.status == 0 then
      itemObj:getChild("btn_dotask"):setTitle(GetS(6660209))
      taskCtrl:setSelectedIndex(0)
    elseif data.info.status == 1 then
      taskCtrl:setSelectedIndex(3)
    end
  elseif data.info.status == 0 then
    if data.data.jumpId ~= 0 then
      taskCtrl:setSelectedIndex(0)
    else
      taskCtrl:setSelectedIndex(1)
    end
  elseif data.info.status == 1 then
    taskCtrl:setSelectedIndex(3)
  elseif data.info.status == 2 then
    taskCtrl:setSelectedIndex(2)
  end
  local contentLbl = itemObj:getChild("content_lbl")
  local statusLbl = itemObj:getChild("status_lbl")
  local nameStr = GetInst("CreationCenterInterface"):FormatLenStr(data.data.name, 36)
  contentLbl:setText(nameStr)
  local stStr = string.format("[color=#3D4546]%s[/color]/%s", data.info.progress, data.data.target)
  statusLbl:setText(stStr)
end

function CreatorTasksView:InitCreatorTaskItem(itemObj, data)
  local taskCtrl = itemObj:getController("task_controller")
  local typeCtrl = itemObj:getController("type_controller")
  if data.info.status == 0 then
    if data.data.jumpId ~= 0 then
      taskCtrl:setSelectedIndex(0)
    else
      taskCtrl:setSelectedIndex(1)
    end
  elseif data.info.status == 1 then
    taskCtrl:setSelectedIndex(3)
  elseif data.info.status == 2 then
    taskCtrl:setSelectedIndex(2)
  end
  if data.info.daily == 1 then
    typeCtrl:setSelectedIndex(0)
  elseif data.info.weekly == 1 then
    typeCtrl:setSelectedIndex(1)
  elseif data.info.daily == 0 and data.info.weekly == 0 then
    typeCtrl:setSelectedIndex(2)
  end
  local contentLbl = itemObj:getChild("content_lbl")
  local awardLbl = itemObj:getChild("award_lbl")
  local statusLbl = itemObj:getChild("status_lbl")
  local nameStr = GetInst("CreationCenterInterface"):FormatLenStr(data.data.name, 18)
  contentLbl:setText(nameStr)
  local awardStr = ""
  if data.info.activityVal and 0 < data.info.activityVal then
    awardStr = GetS(6660215) .. "+" .. data.info.activityVal
  end
  if data.info.imaginationVal and 0 < data.info.imaginationVal then
    if awardStr ~= "" then
      awardStr = awardStr + "\t\t"
    end
    awardStr = awardStr .. GetS(6660216) .. "+" .. data.info.imaginationVal
  end
  awardLbl:setText(awardStr)
  local stStr = string.format("[color=#3D4546]%s[/color]/%s", data.info.progress, data.data.target)
  statusLbl:setText(stStr)
end
