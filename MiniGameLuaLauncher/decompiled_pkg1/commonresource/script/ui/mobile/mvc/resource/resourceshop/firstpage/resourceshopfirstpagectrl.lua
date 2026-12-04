local ResourceShopFirstPageCtrl = Class("ResourceShopFirstPageCtrl", ClassList.UIBaseCtrl)

function ResourceShopFirstPageCtrl:Create(param)
  return ClassList.ResourceShopFirstPageCtrl.new(param)
end

function ResourceShopFirstPageCtrl:Init(param)
  self.define.rollingPicInterval = 5
  self.define.rollingPicTime = 2592000
  self.define.rollingPicSeq = 0
  self.define.rollingPicCount = 5
  self.define.changelessPicCount = 4
  self.define.loopPicPath = "data/http/resource/shopFirstPageLoop%s.png_"
  self.define.changelessPicPath = "data/http/resource/shopFirstPageChangeless%s.png_"
  self.define.jumpType = {}
  self.define.jumpType.theme = 1
  self.define.jumpType.ui = 2
  self.define.jumpType.goods = 3
  self.define.choiceItemCount = 12
  self.data = {}
  self.data.isTimerInited = false
  self.data.isTopicPicInited = false
end

function ResourceShopFirstPageCtrl:Start()
  GetInst("ResourceService"):InitResShopMineData()
end

function ResourceShopFirstPageCtrl:Refresh()
  self:Show()
end

function ResourceShopFirstPageCtrl:Show()
  self:ReqChoiceIDList()
  self.view:UpdateLayut()
  self:UpdateCurChoiceList()
  if false == self.data.isTopicPicInited then
    self:ReqTopicList()
  end
end

function ResourceShopFirstPageCtrl:ReqTopicList()
  local function callback()
    self:RespDownloadTopic()
  end
  
  GetInst("ResourceService"):ReqTopicList(callback)
end

function ResourceShopFirstPageCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function ResourceShopFirstPageCtrl:RefreshBtnOnClick()
  self.view:GotoTop()
  self:ReqChoiceIDList()
end

function ResourceShopFirstPageCtrl:StartPicRolling()
  local function changePic()
    if getglobal("ResourceShopFirstPage"):IsShown() then
      self:TurnRightPic()
    end
  end
  
  threadpool:delay(self.define.rollingPicInterval, function()
    self.define.rollingPicSeq = threadpool:timer(self.define.rollingPicTime, self.define.rollingPicInterval, changePic, nil)
  end)
end

function ResourceShopFirstPageCtrl:ResetTime()
  if self.define.rollingPicSeq > 0 and threadpool.reset then
    threadpool:reset(self.define.rollingPicSeq)
  end
end

function ResourceShopFirstPageCtrl:PicLeftBtnClicked()
  local count = self.model:GetLoopPicCount()
  local curPicIndex = self.model:GetCurPicIndex()
  local selectPicIndex = curPicIndex - 1
  if selectPicIndex < 1 then
    selectPicIndex = count
  end
  self:SelectPic(selectPicIndex)
  self:ResetTime()
  standReportEvent("35", "MINI_RESOURCESHOP_MAIN_1", "LeftTurn", "click")
end

function ResourceShopFirstPageCtrl:PicRightBtnClicked()
  self:TurnRightPic()
  self:ResetTime()
  standReportEvent("35", "MINI_RESOURCESHOP_MAIN_1", "RightTurn", "click")
end

function ResourceShopFirstPageCtrl:TurnRightPic()
  local curPicIndex = self.model:GetCurPicIndex()
  local selectPicIndex = curPicIndex + 1
  local count = self.model:GetLoopPicCount()
  if selectPicIndex > count then
    selectPicIndex = 1
  end
  self:SelectPic(selectPicIndex)
end

function ResourceShopFirstPageCtrl:SelectPic(picIndex)
  local picUrl, title = self:GetPicUrlAndTitle(1, picIndex)
  local filename = self:GetPicFileName(1, picIndex)
  self.model:SetCurPicIndex(picIndex)
  self.view:SetPic(filename, picUrl, title)
end

function ResourceShopFirstPageCtrl:PicClicked()
  local curPicIndex = self.model:GetCurPicIndex()
  local param = self.model:GetPicParam(1, curPicIndex)
  self:JumpPage(param)
  standReportEvent("35", "MINI_RESOURCESHOP_MAIN_1", "RecSubjectCard", "click")
end

function ResourceShopFirstPageCtrl:ADFrameClick()
  local index = this:GetClientID()
  local param = self.model:GetPicParam(2, index)
  self:JumpPage(param)
  standReportEvent("35", "MINI_RESOURCESHOP_MAIN_1", "SubjectCard", "click")
end

function ResourceShopFirstPageCtrl:JumpPage(param)
  print("ResourceShopFirstPageCtrl:JumpPage:")
  print(param)
  local param = param
  if param then
    if param.tp == self.define.jumpType.theme then
      print("\232\183\179\232\189\172\228\184\147\233\162\152")
      if param.id then
        GetInst("UIManager"):GetCtrl("ResourceShop"):TabBtnClicked(4)
        GetInst("UIManager"):GetCtrl("ResourceShopTopic"):ShowTopicByThemeID(param.id)
      end
    elseif param.tp == self.define.jumpType.ui or param.action then
      print("\232\183\179\232\189\172UI\230\136\150url")
      if param.action then
        global_jump_ui(param.action, param.action_url)
        if nil == param.action_url then
          GetInst("UIManager"):GetCtrl("ResourceShop"):CloseBtnClicked()
        end
      end
    elseif param.tp == self.define.jumpType.goods then
      print("\232\183\179\232\189\172\229\149\134\229\147\129")
      if param.id then
      end
    end
  end
end

function ResourceShopFirstPageCtrl:RespDownloadTopic()
  print("RespDownloadTopic:")
  local topicconfig = self.model:GetTopicConfig()
  if topicconfig and topicconfig.first_page then
    self.data.isTopicPicInited = true
    print(topicconfig.topic)
    print(topicconfig.first_page)
    self:SelectPic(1)
    if false == self.data.isTimerInited then
      self.data.isTimerInited = true
      self:StartPicRolling()
    end
    self:InitChangelessPic()
  end
end

function ResourceShopFirstPageCtrl:InitChangelessPic()
  for i = 1, 4 do
    local picUrl, title = self:GetPicUrlAndTitle(2, i)
    local filename = self:GetPicFileName(2, i)
    self.view:SetADPic(i, filename, picUrl, title)
  end
end

function ResourceShopFirstPageCtrl:ReqChoiceIDList()
  local officialGoodsList = self.model:GetOfficialGoodsList()
  local playerGoodsList = self.model:GetPlayerGoodsList()
  if officialGoodsList and 0 < #officialGoodsList and playerGoodsList and 0 < #playerGoodsList then
    return
  end
  
  local function callback_choice(officialGoodsList, playerGoodsList)
    self.model.data.officialGoodsList = officialGoodsList
    self.model.data.playerGoodsList = playerGoodsList
    self:RespChoiceList(officialGoodsList, playerGoodsList)
  end
  
  GetInst("ResourceService"):ReqFirstPageChoiceList(callback_choice)
end

function ResourceShopFirstPageCtrl:RespChoiceList(officialGoodsList, playerGoodsList)
  print("RespChoiceList:")
  local choiceList = {}
  for i = 1, #officialGoodsList do
    table.insert(choiceList, officialGoodsList[i])
  end
  for i = 1, #playerGoodsList do
    table.insert(choiceList, playerGoodsList[i])
  end
  
  local function callback(ids, userdata)
    print("RespChoiceList:callback:")
    print(ids)
    print(userdata)
    if userdata and userdata.validids then
      self.model:SetChoiceList(userdata.validids)
    else
      self.model:SetChoiceList(choiceList)
    end
    self:UpdateChoiceList()
  end
  
  GetInst("ResourceService"):ReqResShopSkuInfo(choiceList, callback, {clearemptyids = true})
end

function ResourceShopFirstPageCtrl:UpdateChoiceList()
  local choiceList = self.model:GetNextBatchChoiceList()
  self.view:UpdateChoiceList(choiceList)
end

function ResourceShopFirstPageCtrl:UpdateCurChoiceList()
  local choiceList = self.model:GetCurChoiceList()
  self.view:UpdateChoiceList(choiceList)
end

function ResourceShopFirstPageCtrl:GetItemParam(itemIndex)
  print("ResourceShopFirstPageCtrl:GetItemParam: itemIndex = ", itemIndex)
  local param = {}
  itemIndex = itemIndex - 1
  param.id = self.model:GetGoodsIDByIndex(itemIndex)
  return param
end

function ResourceShopFirstPageCtrl:GetListItemBySkuId(skuid)
  local itemIndex = self.model:GetIndexByGoodsID(skuid)
  if 0 < itemIndex then
    return self.view:GetItemByIndex(itemIndex)
  end
  return nil
end

function ResourceShopFirstPageCtrl:DeleteItem(skuid)
  self.model:DeleteGoodsById(skuid)
  self:UpdateCurChoiceList()
end

function ResourceShopFirstPageCtrl:GetPicUrlAndTitle(nType, index)
  local topicconfig = self.model:GetTopicConfig()
  local url
  local title = ""
  if nType == 1 then
    if topicconfig and topicconfig.first_page and topicconfig.first_page.loop and topicconfig.first_page.loop[index] then
      url = topicconfig.first_page.loop[index].pic
      title = topicconfig.first_page.loop[index].name
    end
  elseif topicconfig and topicconfig.first_page and topicconfig.first_page.static and topicconfig.first_page.static[index] then
    url = topicconfig.first_page.static[index].pic
    title = topicconfig.first_page.static[index].name
  end
  return url, title
end

function ResourceShopFirstPageCtrl:GetPicFileName(nType, index)
  local filename
  local picUrl, title = self:GetPicUrlAndTitle(nType, index)
  if picUrl then
    if nType == 1 then
      filename = string.format(self.define.loopPicPath, index .. "_" .. trimUrlFile(picUrl))
    else
      filename = string.format(self.define.changelessPicPath, index .. "_" .. trimUrlFile(picUrl))
    end
  end
  return filename
end

function ResourceShopFirstPageCtrl:AnotherBatchBtnClick()
  local btnname = this:GetName()
  self:UpdateChoiceList()
  standReportEvent("35", "MINI_RESOURCESHOP_MAIN_1", "ChangeButton", "click")
end
