local MaterialLibFirstPageCtrl = Class("MaterialLibFirstPageCtrl", ClassList.UIBaseCtrl)

function MaterialLibFirstPageCtrl:Create(param)
  return ClassList.MaterialLibFirstPageCtrl.new(param)
end

function MaterialLibFirstPageCtrl:Init(param)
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
  self.define.rollingPicIsFirstShow = {}
  self.data = {}
  self.data.isTimerInited = false
  self.data.isTopicPicInited = false
end

function MaterialLibFirstPageCtrl:Start()
  GetInst("ResourceService"):InitResShopMineData()
end

function MaterialLibFirstPageCtrl:Refresh()
  standReportEvent("5", "MINI_CREATIONCENTER_SELECTEDRESOURCE_1", "-", "view")
  self.define.rollingPicIsFirstShow = {}
end

function MaterialLibFirstPageCtrl:Show()
  self:ReqChoiceIDList()
  self.view:UpdateLayut()
  self:UpdateCurChoiceList()
  if false == self.data.isTopicPicInited then
    self:ReqTopicList()
  end
end

function MaterialLibFirstPageCtrl:ReqTopicList()
  local function callback()
    self:RespDownloadTopic()
  end
  
  GetInst("ResourceService"):ReqTopicList(callback)
end

function MaterialLibFirstPageCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function MaterialLibFirstPageCtrl:RefreshBtnOnClick()
  self.view:GotoTop()
  self:ReqChoiceIDList()
end

function MaterialLibFirstPageCtrl:StartPicRolling()
  local function changePic()
    if getglobal("MaterialLibFirstPage"):IsShown() then
      self:TurnRightPic()
    end
  end
  
  threadpool:delay(self.define.rollingPicInterval, function()
    self.define.rollingPicSeq = threadpool:timer(self.define.rollingPicTime, self.define.rollingPicInterval, changePic, nil)
  end)
end

function MaterialLibFirstPageCtrl:ResetTime()
  if self.define.rollingPicSeq > 0 and threadpool.reset then
    threadpool:reset(self.define.rollingPicSeq)
  end
end

function MaterialLibFirstPageCtrl:PicLeftBtnClicked()
  local count = self.model:GetLoopPicCount()
  local curPicIndex = self.model:GetCurPicIndex()
  local selectPicIndex = curPicIndex - 1
  if selectPicIndex < 1 then
    selectPicIndex = count
  end
  self:SelectPic(selectPicIndex)
  self:ResetTime()
  local exData = {
    standby = 1,
    cid = tostring(G_GetFromMapid())
  }
  standReportEvent("5", "MINI_CREATIONCENTER_SELECTEDRESOURCE_1", "ChangeBanner", "click", exData)
end

function MaterialLibFirstPageCtrl:PicRightBtnClicked()
  self:TurnRightPic()
  self:ResetTime()
  local exData = {
    standby = 2,
    cid = tostring(G_GetFromMapid())
  }
  standReportEvent("5", "MINI_CREATIONCENTER_SELECTEDRESOURCE_1", "ChangeBanner", "click", exData)
end

function MaterialLibFirstPageCtrl:TurnRightPic()
  local curPicIndex = self.model:GetCurPicIndex()
  local selectPicIndex = curPicIndex + 1
  local count = self.model:GetLoopPicCount()
  if selectPicIndex > count then
    selectPicIndex = 1
  end
  self:SelectPic(selectPicIndex)
end

function MaterialLibFirstPageCtrl:SelectPic(picIndex)
  local picUrl, title = self:GetPicUrlAndTitle(1, picIndex)
  local filename = self:GetPicFileName(1, picIndex)
  self.model:SetCurPicIndex(picIndex)
  self.view:SetPic(filename, picUrl, title)
  if not self.define.rollingPicIsFirstShow[picIndex] then
    local exData = {
      slot = tostring(curPicIndex)
    }
    standReportEvent("5", "MINI_CREATIONCENTER_SELECTEDRESOURCE_1", "Banner", "view", exData)
    self.define.rollingPicIsFirstShow[picIndex] = true
  end
end

function MaterialLibFirstPageCtrl:PicClicked()
  local curPicIndex = self.model:GetCurPicIndex()
  local param = self.model:GetPicParam(1, curPicIndex)
  self:JumpPage(param)
  local exData = {
    slot = tostring(curPicIndex)
  }
  standReportEvent("5", "MINI_CREATIONCENTER_SELECTEDRESOURCE_1", "Banner", "click", exData)
end

function MaterialLibFirstPageCtrl:ADFrameClick()
  local index = this:GetClientID()
  local param = self.model:GetPicParam(2, index)
  self:JumpPage(param)
  local exData = {
    cid = tostring(G_GetFromMapid())
  }
  standReportEvent("5", "MINI_CREATIONCENTER_SELECTEDRESOURCE_1", "SubjectBanner", "click", exData)
end

function MaterialLibFirstPageCtrl:JumpPage(param)
  print("MaterialLibFirstPageCtrl:JumpPage:")
  print(param)
  local param = param
  if param then
    if param.tp == self.define.jumpType.theme then
      print("\232\183\179\232\189\172\228\184\147\233\162\152")
      if param.id then
        GetInst("UIManager"):GetCtrl("MaterialLib"):TabBtnClicked(3)
        GetInst("UIManager"):GetCtrl("MaterialLibTopic"):ShowTopicByThemeID(param.id)
      end
    elseif param.tp == self.define.jumpType.ui or param.action then
      print("\232\183\179\232\189\172UI\230\136\150url")
      if param.action then
        global_jump_ui(param.action, param.action_url)
        if nil == param.action_url then
          GetInst("UIManager"):GetCtrl("MaterialLib"):CloseBtnClicked()
        end
      end
    elseif param.tp == self.define.jumpType.goods then
      print("\232\183\179\232\189\172\229\149\134\229\147\129")
      if param.id then
      end
    end
  end
end

function MaterialLibFirstPageCtrl:RespDownloadTopic()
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

function MaterialLibFirstPageCtrl:InitChangelessPic()
  for i = 1, 4 do
    local picUrl, title = self:GetPicUrlAndTitle(2, i)
    local filename = self:GetPicFileName(2, i)
    self.view:SetADPic(i, filename, picUrl, title)
  end
  local exData = {
    cid = tostring(G_GetFromMapid())
  }
  standReportEvent("5", "MINI_CREATIONCENTER_SELECTEDRESOURCE_1", "SubjectBanner", "view", exData)
end

function MaterialLibFirstPageCtrl:ReqChoiceIDList()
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

function MaterialLibFirstPageCtrl:RespChoiceList(officialGoodsList, playerGoodsList)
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

function MaterialLibFirstPageCtrl:UpdateChoiceList()
  local choiceList = self.model:GetNextBatchChoiceList()
  self.view:UpdateChoiceList(choiceList)
end

function MaterialLibFirstPageCtrl:UpdateCurChoiceList()
  local choiceList = self.model:GetCurChoiceList()
  self.view:UpdateChoiceList(choiceList)
end

function MaterialLibFirstPageCtrl:GetItemParam(itemIndex)
  print("MaterialLibFirstPageCtrl:GetItemParam: itemIndex = ", itemIndex)
  local param = {}
  itemIndex = itemIndex - 1
  param.id = self.model:GetGoodsIDByIndex(itemIndex)
  return param
end

function MaterialLibFirstPageCtrl:GetListItemBySkuId(skuid)
  local itemIndex = self.model:GetIndexByGoodsID(skuid)
  if 0 < itemIndex then
    return self.view:GetItemByIndex(itemIndex)
  end
  return nil
end

function MaterialLibFirstPageCtrl:DeleteItem(skuid)
  self.model:DeleteGoodsById(skuid)
  self:UpdateCurChoiceList()
end

function MaterialLibFirstPageCtrl:GetPicUrlAndTitle(nType, index)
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

function MaterialLibFirstPageCtrl:GetPicFileName(nType, index)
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

function MaterialLibFirstPageCtrl:AnotherBatchBtnClick()
  local btnname = this:GetName()
  self:UpdateChoiceList()
  standReportEvent("5", "MINI_CREATIONCENTER_SELECTEDRESOURCE_1", "RecItemChange", "click")
end
