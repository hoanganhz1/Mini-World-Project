local CreateRoleWithSkinView = Class("CreateRoleWithSkinView")

function CreateRoleWithSkinView:onLoad()
  DebugCreateRolePrint("onLoadonLoadonLoadonLoad", self.rootNode)
  if not self.rootNode then
    return
  end
  self.c1Controller = self.rootNode:getController("loader_bg")
  self.btn_OK = self.rootNode:getChild("btn_define")
  self.btn_random = self.rootNode:getChild("btn_random")
  self.loader3d = self.rootNode:getChild("loader3d_js")
  self.btn_custom_head = self.rootNode:getChild("btn_custom_head")
  self.btn_custom_cloth = self.rootNode:getChild("btn_custom_cloth")
  self.btn_custom_pants = self.rootNode:getChild("btn_custom_pants")
  self.btn_custom_shoes = self.rootNode:getChild("btn_custom_shoes")
  self.btn_custom_suit = self.rootNode:getChild("btn_custom_suit")
  self.list_custom_head = self.rootNode:getChild("list_custom_head")
  self.list_custom_cloth = self.rootNode:getChild("list_custom_cloth")
  self.list_custom_pants = self.rootNode:getChild("list_custom_pants")
  self.list_custom_shoes = self.rootNode:getChild("list_custom_shoes")
  self.list_custom_suit = self.rootNode:getChild("list_custom_suit")
  self.text_name = self.rootNode:getChild("text_name")
  self.btn_dice = self.rootNode:getChild("btn_dice")
  self.btn_birthday = self.rootNode:getChild("btn_birthday")
  self.btn_month = self.rootNode:getChild("btn_month")
  self.btn_year = self.rootNode:getChild("btn_year")
  self.btn_month.text = self.btn_month:getChild("text_time")
  self.btn_year.text = self.btn_year:getChild("text_time")
  self.list_month_module = self.rootNode:getChild("list_month")
  self.list_year_module = self.rootNode:getChild("list_year")
  self.MonthIsShow = true
  self.YearIsShow = true
  self.list_month_list = self.list_month_module:getChild("list")
  self.list_year_list = self.list_year_module:getChild("list")
  self.progressBarAge = tolua.cast(self.rootNode:getChild("n59"), "miniui.GSlider")
  self.bubbleAge = self.progressBarAge:getChild("AgeText")
  self.progressBarAgeLong = tolua.cast(self.rootNode:getChild("n64"), "miniui.GSlider")
  self.bubbleAgeLong = self.progressBarAgeLong:getChild("AgeText")
  self.birthdayRedCircle = self.btn_birthday:getChild("img_outerboard2")
  self.birthdayEffect = self.btn_birthday:getTransition("t0")
  self.ageMustTips = self.rootNode:getChild("n51")
  self.pcProgressBar = self.rootNode:getChild("n58")
  self.mobileProgressBar = self.rootNode:getChild("n65")
end

function CreateRoleWithSkinView:GetChild(childName, node)
  if self.uiType == UIType.OgreUI then
    local node = node or self.root
    local selfName = node:GetName()
    local childFullName = selfName .. childName
    return getglobal(childFullName)
  elseif self.uiType == UIType.FGUI then
    local node = node or self.root
    return node:getChild(childName)
  end
end

function CreateRoleWithSkinView:init(baseDefine)
  DebugCreateRolePrint("CreateRoleWithSkinView:init")
  self.curRotateAngle = 0
  self.start_pos = {x = 0, y = 0}
  self.define = {}
  self.define.actorView = {
    cameraWidthFov = 30,
    cameraLookAt = {
      0,
      220,
      -1200,
      0,
      128,
      0
    },
    actorPosition = {
      0,
      25,
      -320
    },
    actorScale = 1,
    actorPosition2 = {
      0,
      -10,
      -320
    },
    actorScale2 = 1,
    actorId = 4000,
    actorAnimType = 3,
    actorBodyType = 3,
    actorDefaultSkin = {
      {partId = 2, partType = 1},
      {partId = 3, partType = 4},
      {partId = 4, partType = 6}
    },
    actorRotateAngle = -25,
    actorAnimId = 100100,
    actorComparePos1 = 170,
    actorComparePos2 = 410,
    actorComparePos3 = 30,
    actorCompareAngle = 360
  }
  self.define.partTypes = baseDefine.dress.partTypes
  self.define.PART_TYPE = baseDefine.PART_TYPE
  self.months_Str = {}
  for i = 1, 12 do
    table.insert(self.months_Str, GetS(4850 + i - 1))
  end
  self:InitBirthMonthPartCellNum(self.list_month_list)
  self:InitNickNameMaxLength()
  DebugCreateRolePrint("CreateRoleWithSkinView:init finish")
  self.bubbleAge:setText(GetS(55498, 0))
  self.bubbleAgeLong:setText(GetS(55498, 0))
end

function CreateRoleWithSkinView:InitCustomSkinLibPage()
end

function CreateRoleWithSkinView:GetPartListView()
  return self.partListView
end

function CreateRoleWithSkinView:InitActor()
  local actorView = self:GetActorView()
  if not actorView then
    return
  end
  self.normalActor = nil
  local actorViewDef = self.define.actorView
  DebugCreateRolePrint("UIActorBodyManager:getAvatarBody", actorViewDef.actorId)
  if self.actor then
    self:ClearActorSkin()
    self.actor = nil
  end
  self.actor = UIActorBodyManager:getAvatarBody(actorViewDef.actorId, false)
  self.actor = tolua.cast(self.actor, "ActorBody")
  self.actor:setBodyType(actorViewDef.actorBodyType)
  self.actor:setScale(actorViewDef.actorScale * 0.8)
  self.actor:addAnimModel(actorViewDef.actorAnimType)
  self.actor:playAnimBySeqId(actorViewDef.actorAnimId)
  self.actor:addAvatarPartModel(actorViewDef.actorDefaultSkin[1].partId, actorViewDef.actorDefaultSkin[1].partType)
  self.actor:addAvatarPartModel(actorViewDef.actorDefaultSkin[2].partId, actorViewDef.actorDefaultSkin[2].partType)
  self.actor:addAvatarPartModel(actorViewDef.actorDefaultSkin[3].partId, actorViewDef.actorDefaultSkin[3].partType)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    actorView:attachActorBody(self.actor, 0, false)
  else
    self.actor:attachUIModelView(actorView, 0, false)
  end
  GetInst("MiniUIEventDispatcher"):addEventListener(self.loader3d, UIEventType_TouchBegin, function(obj, context)
    self.curRotateAngle = actorView:getRotateAngle()
    self.start_pos = context:getInput():getPosition()
    context:captureTouch()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.loader3d, UIEventType_TouchMove, function(obj, context)
    local cur_pos = context:getInput():getPosition()
    local deltaX = cur_pos.x - self.start_pos.x
    if 360 < deltaX then
      deltaX = deltaX - 360
    end
    if deltaX < -360 then
      deltaX = deltaX + 360
    end
    local angle = self.curRotateAngle - deltaX
    actorView:setRotateAngle(angle)
  end)
end

function CreateRoleWithSkinView:PlayDressUpEffect(partList)
  local suitStr = ""
  if type(partList) == "table" then
    for _, value in ipairs(partList) do
      suitStr = suitStr .. tostring(value)
      suitStr = suitStr .. ","
    end
  end
  local faMaleStrTable = {
    "11,13,14",
    "20,22,23,24",
    "99,101,102,104",
    "41,43,44,45"
  }
  local isMale = true
  for _, value in ipairs(faMaleStrTable) do
    if string.find(suitStr, value) then
      isMale = false
      break
    end
  end
  local actorView = self:GetActorView()
  if actorView then
    if isMale then
      actorView:playEffect("createrole_male", 0)
    else
      actorView:playEffect("createrole_female", 0)
    end
  end
end

function CreateRoleWithSkinView:GetActor()
  return self.actor
end

function CreateRoleWithSkinView:ClearAllActor()
  self.actors = {}
  self.applySkinActors = {}
  self.actor = nil
end

function CreateRoleWithSkinView:DetachAllActor()
  local actorView = self:GetActorView()
  if actorView == nil then
    return
  end
  actorView:detachActorBody()
end

function CreateRoleWithSkinView:AttachAllActor()
end

function CreateRoleWithSkinView:UpdatePartTypeTab(curPartTabType)
end

function CreateRoleWithSkinView:updateSelectdIndex(index)
  index = 1
  self.c1Controller:setSelectedIndex(index or 0)
end

function CreateRoleWithSkinView:GetActorView()
  if self.loader3d and not tolua.isnull(self.loader3d) then
    return self.loader3d:getOrInitModelView()
  end
end

function CreateRoleWithSkinView:UpdatePartListView(partType, skinPartTypeDefs, skinListData, curPartsRecord)
  if partType == 10 or partType == 11 then
    self:UpdatePartModelCell(partType, skinListData)
  else
    self:UpdatePartCell(partType, skinPartTypeDefs, curPartsRecord)
  end
end

function CreateRoleWithSkinView:UpdatePartModelCell(partType, skinListData)
  local listPart = self.list_custom_suit
  if partType == 11 then
    listPart = self.list_custom_suit
  end
  self:UpdatePartModelCellView(listPart, skinListData)
end

function CreateRoleWithSkinView:UpdatePartModelCellView(listPart, skinListData)
  if skinListData == nil then
    return
  end
  local actorViewDef = self.define.actorView
  listPart:removeChildrenToPool()
  for index, value in ipairs(skinListData) do
    local item = UIPackage:createObject("newcreaterole_v2", "btn_model")
    listPart:addChild(item)
    local loader3d_model = item:getChild("loader3d_model")
    if value then
      local roleview = loader3d_model:getOrInitModelView()
      local actor = UIActorBodyManager:getSkinBody(value.ID, false)
      actor:setScale(1.15)
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        roleview:attachActorBody(actor, 0, false)
      else
        actor:attachUIModelView(roleview, 0, false)
      end
    end
  end
  listPart:setNumItems(listPart:numChildren())
end

function CreateRoleWithSkinView:ShowSelectActor(skinDef)
  local actorView = self:GetActorView()
  local actor = UIActorBodyManager:getAvatarBody(self.define.actorView.actorId, false)
  actor = tolua.cast(actor, "ActorBody")
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    actorView:detachActorBody(actor)
  else
    actor:detachUIModelView(actorView)
  end
  if self.normalActor then
    UIActorBodyManager:releaseSkinBodyWithoutCache(self.normalActor)
    self.normalActor = nil
  end
  self.normalActor = UIActorBodyManager:getSkinBodyWithoutCache(skinDef.ID)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    actorView:attachActorBody(self.normalActor, 0, false)
  else
    self.normalActor:attachUIModelView(actorView, 0, false)
  end
end

function CreateRoleWithSkinView:UpdatePartCell(partType, skinPartDefs, curPartsRecord)
  local listPart = self.list_custom_head
  if partType == self.define.PART_TYPE.HEAD then
    listPart = self.list_custom_head
  elseif partType == self.define.PART_TYPE.CLOTH then
    listPart = self.list_custom_cloth
  elseif partType == self.define.PART_TYPE.PANTS then
    listPart = self.list_custom_pants
  elseif partType == self.define.PART_TYPE.SHOES then
    listPart = self.list_custom_shoes
  end
  self:UpdatePartCellIcon(listPart, skinPartDefs, curPartsRecord)
end

function CreateRoleWithSkinView:UpdatePartCellIcon(listPart, skinPartDefs, curPartsRecord)
  if not skinPartDefs then
    return
  end
  listPart:removeChildrenToPool()
  for index, value in ipairs(skinPartDefs) do
    local item = UIPackage:createObject("newcreaterole_v2", "btn_avatar")
    listPart:addChild(item)
    local loader_avatar = item:getChild("loader_avatar")
    local check1 = item:getChild("n7")
    local check2 = item:getChild("n8")
    check1:setVisible(false)
    check2:setVisible(false)
    if value then
      loader_avatar:setIcon(string.format("ui/roleicons/avatar_icon1000_%s.png", value.ModelID))
      if value.Part == self.define.PART_TYPE.HEAD and value.ModelID == 392 then
        loader_avatar:setY(0)
      end
      if curPartsRecord and curPartsRecord.ModelID == value.ModelID then
        check1:setVisible(true)
        check2:setVisible(true)
      end
    end
  end
  listPart:setNumItems(listPart:numChildren())
end

function CreateRoleWithSkinView:ForceSelectCell(partDef, skinPartTypeDefs, curPartType, unSelect)
  if partDef.Part ~= curPartType then
    return
  end
  if partDef.Part == self.define.PART_TYPE.HEAD then
    listPart = self.list_custom_head
  elseif partDef.Part == self.define.PART_TYPE.CLOTH then
    listPart = self.list_custom_cloth
  elseif partDef.Part == self.define.PART_TYPE.PANTS then
    listPart = self.list_custom_pants
  elseif partDef.Part == self.define.PART_TYPE.SHOES then
    listPart = self.list_custom_shoes
  end
  for index, value in pairs(skinPartTypeDefs) do
    local cell = listPart:getChildAt(index - 1)
    if cell then
      local check1 = cell:getChild("n7")
      local check2 = cell:getChild("n8")
      check1:setVisible(false)
      check2:setVisible(false)
      if partDef.ModelID == value.ModelID then
        local doSelect = unSelect ~= true
        check1:setVisible(doSelect)
        check2:setVisible(doSelect)
      end
    end
  end
end

function CreateRoleWithSkinView:InitNickNameMaxLength()
  if not IsOverseasVer() and not isAbroadEvn() then
    return
  end
  local cur_lang = get_game_lang()
  local max_len = 0
  local max_char_11_lang = {
    gb_enumLang.LANGUAGE_ZHTW,
    gb_enumLang.LANGUAGE_JPN,
    gb_enumLang.LANGUAGE_KOR
  }
  local max_char_23_lang = {
    gb_enumLang.LANGUAGE_ZH,
    gb_enumLang.LANGUAGE_EN,
    gb_enumLang.LANGUAGE_THA,
    gb_enumLang.LANGUAGE_ESN,
    gb_enumLang.LANGUAGE_PTB,
    gb_enumLang.LANGUAGE_FRA,
    gb_enumLang.LANGUAGE_ARA,
    gb_enumLang.LANGUAGE_VIE,
    gb_enumLang.LANGUAGE_RUS,
    gb_enumLang.LANGUAGE_TUR,
    gb_enumLang.LANGUAGE_ITA,
    gb_enumLang.LANGUAGE_GER,
    gb_enumLang.LANGUAGE_IND,
    gb_enumLang.LANGUAGE_MSA,
    gb_enumLang.LANGUAGE_MAX
  }
  for _, value in ipairs(max_char_11_lang) do
    if cur_lang == value then
      max_len = 11
    end
  end
  if max_len == 0 then
    for _, value in ipairs(max_char_23_lang) do
      if cur_lang == value then
        max_len = 23
      end
    end
  end
  if max_len == 0 then
    self.text_name:setMaxLength(23)
  else
    self.text_name:setMaxLength(max_len)
  end
end

function CreateRoleWithSkinView:NickNameMaxLengthForceChange(max_len)
  self.text_name:setMaxLength(max_len)
end

function CreateRoleWithSkinView:RefreshNameShow(nickName)
  Log("CreateRoleWithSkinView refreshNameShow  name = " .. nickName)
  self.text_name:setText(nickName)
end

function CreateRoleWithSkinView:ShowMonthList(doShow)
  self.list_month_module:setVisible(doShow)
  self.MonthIsShow = doShow
end

function CreateRoleWithSkinView:ShowYearList(doShow)
  self.list_year_module:setVisible(doShow)
  self.YearIsShow = doShow
end

function CreateRoleWithSkinView:ClearActorSkin()
  local actorView = self:GetActorView()
  local actor = UIActorBodyManager:getAvatarBody(self.define.actorView.actorId, false)
  actor = tolua.cast(actor, "ActorBody")
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    actorView:detachActorBody(actor)
  else
    actor:detachUIModelView(actorView)
  end
  if self.normalActor then
    UIActorBodyManager:releaseSkinBodyWithoutCache(self.normalActor)
    self.normalActor = nil
  end
end

function CreateRoleWithSkinView:InitBirthMonthPartCellNum(listPart)
  for i = 1, 12 do
    local cell = listPart:getChildAt(i - 1)
    if cell then
      local text_time1 = cell:getChild("text_time1")
      local text_time2 = cell:getChild("text_time2")
      text_time1:setText(self.months_Str[i])
      text_time2:setText(self.months_Str[i])
      cell:setCustomData(i)
    end
  end
end

function CreateRoleWithSkinView:RefreshYearListItem(item, index, value)
  if item then
    local text_time1 = item:getChild("text_time1")
    local text_time2 = item:getChild("text_time2")
    text_time1:setText(tostring(value))
    text_time2:setText(tostring(value))
  end
end

function CreateRoleWithSkinView:SetMonthBtnText(mouthNum)
  self.btn_month.text:setText(self.months_Str[mouthNum] or 1)
end

function CreateRoleWithSkinView:SetYearBtnText(value)
  self.btn_year.text:setText(value)
end

function CreateRoleWithSkinView:ScaleBirthdayBtn(value)
  local itemNode = tolua.cast(self.btn_birthday, "miniui.GObject")
  itemNode:setScale(value, value)
end

function CreateRoleWithSkinView:PlayNPCMove(roleType, callback)
  local loader3dName, animationName
  local controller_npc = self.rootNode:getController("npcType")
  if roleType == 3 then
    animationName = "tumeimei_move"
    loader3dName = "loader3d_tumeimei_right"
    if controller_npc then
      controller_npc:setSelectedIndex(0)
    end
  elseif roleType == 4 then
    animationName = "misira_move"
    loader3dName = "loader3d_right"
    if controller_npc then
      controller_npc:setSelectedIndex(1)
    end
  end
  DebugGuideLog("\229\136\155\232\167\146NPC\229\138\168\231\148\187 animationName=", animationName, ",loader3dName=", loader3dName)
  local rightRoleLoader3D = self.rootNode:getChildByPath(loader3dName)
  
  local function getActorView()
    if rightRoleLoader3D and not tolua.isnull(rightRoleLoader3D) then
      return rightRoleLoader3D:getOrInitModelView()
    end
  end
  
  local actorViewDef = {
    actorId = 4000,
    actorBodyType = 3,
    actorScale = 1.3,
    actorAnimType = 3,
    actorAnimId = 100101
  }
  local actor = UIActorBodyManager:getSkinBody(roleType, false)
  actor:setBodyType(actorViewDef.actorBodyType)
  actor:setScale(actorViewDef.actorScale * 0.8)
  actor:addAnimModel(actorViewDef.actorAnimType)
  actor:playAnimBySeqId(actorViewDef.actorAnimId)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    getActorView():attachActorBody(actor, 0, false)
  else
    actor:attachUIModelView(getActorView(), 0, false)
  end
  getActorView():setRotateAngle(45)
  if not animationName then
    if callfunc then
      callfunc()
    end
    return
  end
  local animation = self.rootNode:getTransition(animationName)
  
  local function callfunc()
    DebugGuideLog("npc\229\138\168\231\148\187\230\146\173\230\148\190\229\174\140\230\136\144")
    actor:playAnimBySeqId(100140)
    actor:playAnimBySeqId(100100)
    threadpool:work(function()
      threadpool:wait(0)
      DebugGuideLog("npc\229\138\168\231\148\187\230\146\173\230\148\190\229\174\140\230\136\144\229\155\158\232\176\131")
      if callback then
        callback()
      end
    end)
  end
  
  GetInst("MiniUIComponents"):run(animation, "Transition.play", callfunc)
  DebugGuideLog("npc\229\138\168\231\148\187\230\146\173\230\148\190")
end
