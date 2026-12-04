local PetNestCtrl = Class("PetNestCtrl", ClassList.UIBaseCtrl)
local my_global = _G.mnw_my_global

function ModifyNickBtn_OnClick()
  local curPetData = GetInst("HomeLandDataManager"):GetCurPetData()
  if curPetData.examine_state and curPetData.examine_state == 3 then
    ShowGameTips(GetS(20670), 3)
    return
  end
  local edit = getglobal("PetNickModifyFrameContentNameEdit")
  local editText = edit:GetText()
  if get_game_env() < 10 and not checkStringValid(editText) then
    ShowGameTips(GetS(41614), 3)
    edit:Clear()
    return
  end
  if DefMgr:checkFilterString(editText) then
    ShowGameTips(GetS(121), 3)
    edit:Clear()
    return
  end
  if not ifNetworkStateOK() then
    ShowGameTips(GetS(37), 3)
    edit:Clear()
    return
  end
  
  local function call_back(ret)
    if ret and ret.ret == 0 and ret.data then
      ShowGameTips(GetS(41615), 3)
      GetInst("HomeLandDataManager"):UpdateCurPetData(ret.data)
      local ctrl = GetInst("UIManager"):GetCtrl("PetNest", "uiCtrlOpenList")
      if ctrl then
        ctrl.view:UpdateCurPetExamineState(ret.data.examine_state)
      end
    elseif ret and ret.ret == 261 then
      ShowGameTips(GetS(37), 3)
    elseif ret and ret.ret == 262 then
      ShowGameTips(GetS(121), 3)
    elseif ret and ret.ret == 263 then
      ShowGameTips(GetS(41619), 3)
    elseif ret and ret.ret == 264 then
      ShowGameTips(GetS(41616), 3)
    elseif ret and ret.ret == 265 then
      ShowGameTips(GetS(20670), 3)
    end
  end
  
  local url_ = g_http_common .. "/miniw/manor?act=pet_modify_name&name=" .. editText .. "&" .. "pet_server_id=" .. curPetData.pet_server_id .. "&" .. http_getS1Map()
  local session_id = get_session_id()
  local log_id = get_log_id()
  local scene_id = get_scene_id()
  url_ = url_ .. "&session_id=" .. session_id .. "&log_id=" .. log_id .. "&scene_id=" .. scene_id
  threadpool:work(function()
    ns_http.func.rpc(url_, call_back, nil, nil, true)
  end)
  edit:Clear()
  getglobal("PetNickModifyFrame"):Hide()
end

function CancelNickBtn_OnClick()
  getglobal("PetNickModifyFrame"):Hide()
end

function checkStringValid(inputstr)
  if #inputstr <= 0 then
    return false
  end
  local i = 1
  while true do
    local curByte = string.byte(inputstr, i)
    local byteCount = 1
    if 239 < curByte then
      byteCount = 4
    elseif 223 < curByte then
      byteCount = 3
    elseif 128 < curByte then
      byteCount = 2
    else
      byteCount = 1
    end
    if (not (48 <= curByte) or not (curByte <= 57)) and (not (65 <= curByte) or not (curByte <= 90)) and (not (97 <= curByte) or not (curByte <= 122)) and not (223 < curByte) then
      return false
    end
    i = i + byteCount
    if i > #inputstr then
      break
    end
  end
  return true
end

function PetNestCtrl:Create(param)
  return ClassList.PetNestCtrl.new(param)
end

function PetNestCtrl:Init(param)
  self.param = param
  self.define.PetNestTabs = {
    tabinfo = {
      {
        index = 1,
        name = GetS(41263),
        nColor = {
          191,
          228,
          227
        },
        cColor = {
          76,
          76,
          76
        }
      },
      {
        index = 2,
        name = GetS(41264),
        nColor = {
          191,
          228,
          227
        },
        cColor = {
          76,
          76,
          76
        }
      },
      {
        index = 3,
        name = GetS(41265),
        nColor = {
          191,
          228,
          227
        },
        cColor = {
          76,
          76,
          76
        }
      }
    },
    tabIndex = 1,
    curTabIndex = 0
  }
  self.define.PetState = {
    [1] = {
      name = GetS(41651),
      uvName = "label_information_green"
    },
    [2] = {
      name = GetS(41652),
      uvName = "label_information_share"
    },
    [3] = {
      name = GetS(41653),
      uvName = "label_information_download"
    }
  }
  self.define.PetNestText = {
    GetS(41259),
    GetS(41260)
  }
  self.define.PetQuality = {
    [1] = {
      name = GetS(41005),
      uvName = "label_map_gray"
    },
    [2] = {
      name = GetS(41006),
      uvName = "label_map_blue"
    },
    [3] = {
      name = GetS(41007),
      uvName = "label_map_purple"
    },
    [4] = {
      name = GetS(41008),
      uvName = "label_map_orange"
    }
  }
  self.define.PetExp = {
    [1] = {
      uvName = "img_board_load_top"
    },
    [2] = {
      uvName = "img_board_load_top_y"
    }
  }
  self.define.PetGrowStage = {
    [1] = {
      name = GetS(41270)
    },
    [2] = {
      name = GetS(41271)
    },
    [3] = {
      name = GetS(41272)
    },
    [4] = {
      name = GetS(41273)
    },
    [5] = {
      name = GetS(41274)
    }
  }
  self.define.ExpUV = {
    "img_board_load_top",
    "img_board_load_top_y"
  }
  self.define.CharacteristicCount = 4
  self.define.CurSkillIndex = 0
  self.define.CurPetSkills = {
    0,
    0,
    0,
    0
  }
  self.define.CurSelectPetIndex = 0
  self.define.LastSelectPetIndex = 0
  self.define.PetMLimit = 0
  self.define.EvolutionCount = 3
  self.define.ClickBtnInterval = 1
  self.useBtnClickTime = 0
end

function PetNestCtrl:Start()
  self.model:SetIncomingParam(self.param)
end

function PetNestCtrl:Refresh()
  self:ShowUI()
  standReportEvent("616", "MINI_MY_HOMELAND_PET_CONTAINER", "-", "view")
  standReportEvent("616", "MINI_MY_HOMELAND_PET_CONTAINER", "Close", "view")
  standReportEvent("616", "MINI_MY_HOMELAND_PET_CONTAINER", "Explore", "view")
  standReportEvent("616", "MINI_MY_HOMELAND_PET_LIST", "-", "view")
end

function PetNestCtrl:Reset()
end

function PetNestCtrl:GetAllPetData()
  if self.define.isClientOpenHost then
    return GetInst("HomeLandDataManager"):GetFriendAllPetData()
  else
    return GetInst("HomeLandDataManager"):GetAllPetData()
  end
end

function PetNestCtrl:GetPetUpperLimit()
  if self.define.isClientOpenHost then
    return GetInst("HomeLandDataManager"):GetFriendPetUpperLimit()
  else
    return GetInst("HomeLandDataManager"):GetPetUpperLimit()
  end
end

function PetNestCtrl:GetPetCount()
  if self.define.isClientOpenHost then
    return GetInst("HomeLandDataManager"):GetFriendPetCount()
  else
    return GetInst("HomeLandDataManager"):GetPetCount()
  end
end

function PetNestCtrl:GetCurPetData()
  if self.define.isClientOpenHost then
    return GetInst("HomeLandDataManager"):GetFriendCurPetData()
  else
    return GetInst("HomeLandDataManager"):GetCurPetData()
  end
end

function PetNestCtrl:SetCurPetData(index)
  if self.define.isClientOpenHost then
    GetInst("HomeLandDataManager"):SetFriendCurPetData(index)
  else
    GetInst("HomeLandDataManager"):SetCurPetData(index)
  end
end

function PetNestCtrl:ResqAllPetInfo()
  local data = self:GetAllPetData()
  if type(data) == "table" then
    self.define.PetLimit = self:GetPetUpperLimit()
    local petcount = self:GetPetCount()
    if 0 < petcount then
      self.define.CurSelectPetIndex = 1
      self:SetCurPetData(1)
      self.view:RefreshList(petcount, self.define.PetLimit)
      local petdata = self:GetAllPetData()
      for k, v in ipairs(petdata) do
        standReportEvent("616", "MINI_MY_HOMELAND_PET_LIST", "Pet", "view", {
          standby1 = tostring(v.pet_id)
        })
      end
      self:AttributesTab_OnClick()
      local curPetData = self:GetCurPetData()
      self.view:ShowCurPetInfo(curPetData)
      self.view:UpdateCurPetExamineState(curPetData.examine_state)
      if self.define.isClientOpenHost then
        self.view:hideInClientView()
      else
        self.view:ShowEvolutionInfo(curPetData)
        self.view:ShowGroomInfo(curPetData)
      end
    else
      self.view:RefreshList(petcount, self.define.PetLimit)
      local petdata = self:GetAllPetData()
      for k, v in ipairs(petdata) do
        standReportEvent("616", "MINI_MY_HOMELAND_PET_LIST", "Pet", "view", {
          standby1 = tostring(v.pet_id)
        })
      end
    end
  end
end

function PetNestCtrl:ResqPetEvolution(data)
  ShowGameTipsWithoutFilter(GetS(41463), 3)
  local curPetData = GetInst("HomeLandDataManager"):GetCurPetData()
  GetInst("HomeLandDataManager"):UpdateCurPetData(data)
  curPetData = GetInst("HomeLandDataManager"):GetCurPetData()
  GetInst("PetPlayDataManager"):SetGroomItemData({})
  self.view:UpdateGroomAddMaterials()
  self.view:ShowCurPetInfo(curPetData)
  self.view:ShowEvolutionInfo(curPetData)
  self.view:ShowGroomInfo(curPetData)
  local petDef = DefMgr:getPetDef(data.pet_id, data.pet_state, data.pet_quality)
  if petDef then
    local monsterDef = MonsterCsv:get(petDef.MonsterID)
    if monsterDef then
      HomelandCallModuleScript("HomelandPetModule", "spawnPet", monsterDef.ID, data.pet_server_id, data.pet_name or monsterDef.Name, true, petDef.PetID, petDef.Stage, petDef.PetQuality)
    end
  end
  local petcount = GetInst("HomeLandDataManager"):GetPetCount()
  self.view:RefreshList(petcount, self.define.PetLimit)
  local petdata = self:GetAllPetData()
  for k, v in ipairs(petdata) do
    standReportEvent("616", "MINI_MY_HOMELAND_PET_LIST", "Pet", "view", {
      standby1 = tostring(v.pet_id)
    })
  end
end

function PetNestCtrl:ResqPetGroom(data)
  self.model:setPreTrainData(data)
  local isGroomSave = data and (not data.action or data.action == 2)
  if isGroomSave then
    ShowGameTipsWithoutFilter(GetS(41462), 3)
    self.view:updatePetTrainSuccess(GetInst("HomeLandDataManager"):GetCurPetData(), data)
    self:ReprotTrainBtnView()
    self:PetBtnReport(nil, "TrainSureButton", true, true)
    return
  end
  self:RefreshPetTrain()
  local GroomItem = GetInst("PetPlayDataManager"):GetGroomItemData()
  if GroomItem then
    self:UpdateGroomAddMaterials(GroomItem)
  end
  self:ReprotTrainBtnView()
end

function PetNestCtrl:ResqPetRelease(data, pet_serverid)
  if data then
    GetInst("HomeLandDataManager"):FreePetData(pet_serverid)
    self.define.PetLimit = GetInst("HomeLandDataManager"):GetPetUpperLimit()
    local petcount = GetInst("HomeLandDataManager"):GetPetCount()
    self.define.CurSelectPetIndex = 1
    GetInst("HomeLandDataManager"):SetCurPetData(1)
    self.view:RefreshList(petcount, self.define.PetLimit)
    local petdata = self:GetAllPetData()
    for k, v in ipairs(petdata) do
      standReportEvent("616", "MINI_MY_HOMELAND_PET_LIST", "Pet", "view", {
        standby1 = tostring(v.pet_id)
      })
    end
    self:AttributesTab_OnClick()
    local curPetData = GetInst("HomeLandDataManager"):GetCurPetData()
    self.view:ShowCurPetInfo(curPetData)
    self.view:ShowEvolutionInfo(curPetData)
    self.view:ShowGroomInfo(curPetData)
    self:ShowReleasePetReturnData(data)
    self.view:UpdateCurPetExamineState(curPetData.examine_state)
  end
end

function PetNestCtrl:ResqSummonPet(data)
  if data then
    GetInst("HomeLandDataManager"):UpdatePetData(data)
    self.define.PetLimit = GetInst("HomeLandDataManager"):GetPetUpperLimit()
    local petcount = GetInst("HomeLandDataManager"):GetPetCount()
    self.view:RefreshList(petcount, self.define.PetLimit)
    local petdata = self:GetAllPetData()
    for k, v in ipairs(petdata) do
      standReportEvent("616", "MINI_MY_HOMELAND_PET_LIST", "Pet", "view", {
        standby1 = tostring(v.pet_id)
      })
    end
    local curPetData = GetInst("HomeLandDataManager"):GetCurPetData()
    self.view:ShowCurPetBtnState(curPetData.pet_server_id)
    local pet_state = self.view:GetStateByServerId(curPetData.pet_server_id)
    local petDef = DefMgr:getPetDef(curPetData.pet_id, curPetData.pet_state, curPetData.pet_quality)
    local monsterDef = MonsterCsv:get(petDef.MonsterID)
    if tonumber(pet_state) == 3 then
      standReportEvent("616", "MINI_MY_HOMELAND_PET_DETAIL", "CancelCall", "view", {
        standby1 = tostring(curPetData.pet_id),
        standby2 = curPetData.pet_name or monsterDef.Name,
        standby3 = tostring(curPetData.pet_quality)
      })
    else
      standReportEvent("616", "MINI_MY_HOMELAND_PET_DETAIL", "Call", "view", {
        standby1 = tostring(curPetData.pet_id),
        standby2 = curPetData.pet_name or monsterDef.Name,
        standby3 = tostring(curPetData.pet_quality)
      })
    end
  end
end

function PetNestCtrl:ShowUI()
  self.define.isClientOpenHost = self.model:isClientOpenHost()
  self.view:DetachView()
  self:ResetData()
  self:UpdateGroomAddMaterials()
  self:ResqAllPetInfo()
  self:UpdateTitle()
end

function PetNestCtrl:ResetData()
  self.define.CurSelectPetIndex = 0
  self.define.LastSelectPetIndex = 0
  self.define.CurSkillIndex = 0
  self.define.CurPetSkills = {
    0,
    0,
    0,
    0
  }
  self.useBtnClickTime = 0
  self.model:setPreTrainData(nil)
end

function PetNestCtrl:TableCellAtIndex(index)
  local petdata = self:GetAllPetData()
  return self.view:TableCellAtIndex(petdata, index)
end

function PetNestCtrl:NumberOfCellsInTableView()
  local count = self:GetPetCount()
  return self.view:NumberOfCellsInTableView(count)
end

function PetNestCtrl:TableCellSizeForIndex(index)
  return self.view:TableCellSizeForIndex(index)
end

function PetNestCtrl:TableCellWillRecycle(cell)
  if cell then
    cell:Hide()
  end
end

function PetNestCtrl:CloseBtn_OnClick()
  self:ResetData()
  self.view:DetachView()
  self.view:ShowCharacteristicContent(false)
  GetInst("PetPlayDataManager"):Init()
  GetInst("UIManager"):Close(self.define.uiName)
  standReportEvent("616", "MINI_MY_HOMELAND_PET_CONTAINER", "Close", "click")
end

function PetNestCtrl:PetExploreBtn_OnClick()
  local function callback(data, explore_list)
    self.view:ShowCharacteristicContent(false)
    
    GetInst("UIManager"):Close(self.define.uiName)
    GetInst("HomeLandDataManager"):SetAllExploreMapData(data)
    GetInst("HomeLandDataManager"):SetAllExploreMapPastState(explore_list)
    GetInst("UIManager"):Open("PetExplore", {
      enterUIName = self.define.uiName
    })
  end
  
  if self.define.isClientOpenHost then
    local uin = GetInst("HomeLandDataManager"):GetCurVisiteHomeMapUin()
    GetInst("HomeLandService"):ReqAllPetExploreInfo(callback, uin)
  else
    GetInst("HomeLandService"):ReqAllPetExploreInfo(callback)
  end
  standReportEvent("616", "MINI_MY_HOMELAND_PET_CONTAINER", "Explore", "click")
end

function PetNestCtrl:SynthesisPetBtn_OnClick()
end

function PetNestCtrl:PetBtn_OnClick()
  local id = this:GetClientID()
  local index = id + 1
  if index == self.define.CurSelectPetIndex then
    return
  end
  if self.define.PetNestTabs.curTabIndex == self.define.PetNestTabs.tabinfo[3].index then
    self.view:ShowGroomPlane(nil)
  end
  self:UpdateGroomAddMaterials()
  self.view:ShowCharacteristicContent(false)
  self.define.LastSelectPetIndex = self.define.CurSelectPetIndex
  self.define.CurSelectPetIndex = index
  self.view:UpdatePetBtnSelectState(this, index)
  self:SetCurPetData(index)
  local curPetData = self:GetCurPetData()
  self.view:ShowCurPetInfo(curPetData)
  if self.define.isClientOpenHost then
    self.view:UpdatePetState(this, curPetData.pet_server_id)
    self.view:UpdateCurPetExamineState(curPetData.examine_state)
    self.view:hideInClientView()
  else
    self.view:ShowEvolutionInfo(curPetData)
    self.view:ShowGroomInfo(curPetData)
    self.view:UpdatePetState(this, curPetData.pet_server_id)
    self.view:UpdateCurPetExamineState(curPetData.examine_state)
  end
  standReportEvent("616", "MINI_MY_HOMELAND_PET_LIST", "Pet", "click", {
    standby1 = tostring(curPetData.pet_id)
  })
  local petDef = DefMgr:getPetDef(curPetData.pet_id, curPetData.pet_state, curPetData.pet_quality)
  local monsterDef = MonsterCsv:get(petDef.MonsterID)
  standReportEvent("616", "MINI_MY_HOMELAND_PET_DETAIL", "-", "view", {
    standby1 = tostring(curPetData.pet_id),
    standby2 = curPetData.pet_name or monsterDef.Name,
    standby3 = tostring(curPetData.pet_quality)
  })
  standReportEvent("616", "MINI_MY_HOMELAND_PET_DETAIL", "Attribute", "view", {
    standby1 = tostring(curPetData.pet_id),
    standby2 = curPetData.pet_name or monsterDef.Name,
    standby3 = tostring(curPetData.pet_quality)
  })
  standReportEvent("616", "MINI_MY_HOMELAND_PET_DETAIL", "EvolutionTab", "view", {
    standby1 = tostring(curPetData.pet_id),
    standby2 = curPetData.pet_name or monsterDef.Name,
    standby3 = tostring(curPetData.pet_quality)
  })
  standReportEvent("616", "MINI_MY_HOMELAND_PET_DETAIL", "TrainTab", "view", {
    standby1 = tostring(curPetData.pet_id),
    standby2 = curPetData.pet_name or monsterDef.Name,
    standby3 = tostring(curPetData.pet_quality)
  })
end

function PetNestCtrl:AttributesTab_OnClick()
  self.view:ShowExp(false)
  local count = self:GetPetCount()
  if count == 0 then
    return
  end
  local showType = self.define.PetNestTabs.tabinfo[1].index
  if showType == self.define.PetNestTabs.curTabIndex then
    return
  end
  self:ResetPetTrain()
  self.view:ShowCharacteristicContent(false)
  self.define.PetNestTabs.curTabIndex = showType
  self.view:UpdateTabBtnState(showType)
  self.view:ShowAttributesPlane()
  local curPetData = self:GetCurPetData()
  self.view:ShowPetAttributes(curPetData)
  local petDef = DefMgr:getPetDef(curPetData.pet_id, curPetData.pet_state, curPetData.pet_quality)
  local monsterDef = MonsterCsv:get(petDef.MonsterID)
  standReportEvent("616", "MINI_MY_HOMELAND_PET_DETAIL", "Attribute", "click", {
    standby1 = tostring(curPetData.pet_id),
    standby2 = curPetData.pet_name or monsterDef.Name,
    standby3 = tostring(curPetData.pet_quality)
  })
  standReportEvent("616", "MINI_MY_HOMELAND_PET_DETAIL", "Free", "view", {
    standby1 = tostring(curPetData.pet_id),
    standby2 = curPetData.pet_name or monsterDef.Name,
    standby3 = tostring(curPetData.pet_quality)
  })
  standReportEvent("616", "MINI_MY_HOMELAND_PET_DETAIL", "Changename", "view", {
    standby1 = tostring(curPetData.pet_id),
    standby2 = curPetData.pet_name or monsterDef.Name,
    standby3 = tostring(curPetData.pet_quality)
  })
end

function PetNestCtrl:EvolutionTab_OnClick()
  local showType = self.define.PetNestTabs.tabinfo[2].index
  if showType == self.define.PetNestTabs.curTabIndex then
    return
  end
  self.view:ShowExp(true)
  local count = GetInst("HomeLandDataManager"):GetPetCount()
  if count == 0 then
    return
  end
  self:ResetPetTrain()
  self.view:ShowCharacteristicContent(false)
  self.define.PetNestTabs.curTabIndex = showType
  self.view:UpdateTabBtnState(showType)
  self.view:ShowEvolutionPlane()
  local curPetData = GetInst("HomeLandDataManager"):GetCurPetData()
  self.view:ShowPetAttributes(curPetData)
  local petDef = DefMgr:getPetDef(curPetData.pet_id, curPetData.pet_state, curPetData.pet_quality)
  local monsterDef = MonsterCsv:get(petDef.MonsterID)
  standReportEvent("616", "MINI_MY_HOMELAND_PET_DETAIL", "EvolutionTab", "click", {
    standby1 = tostring(curPetData.pet_id),
    standby2 = curPetData.pet_name or monsterDef.Name,
    standby3 = tostring(curPetData.pet_quality)
  })
  if self.view.evolutionInfo:IsShown() then
    standReportEvent("616", "MINI_MY_HOMELAND_PET_DETAIL", "EvolutionButton", "view", {
      standby1 = tostring(curPetData.pet_id),
      standby2 = curPetData.pet_name or monsterDef.Name,
      standby3 = tostring(curPetData.pet_quality)
    })
  end
end

function PetNestCtrl:GroomTab_OnClick()
  self.view:ShowExp(false)
  local count = GetInst("HomeLandDataManager"):GetPetCount()
  if count == 0 then
    return
  end
  local showType = self.define.PetNestTabs.tabinfo[3].index
  if showType == self.define.PetNestTabs.curTabIndex then
    return
  end
  self.define.PetNestTabs.curTabIndex = showType
  self.view:UpdateTabBtnState(showType)
  self:RefreshPetTrain()
  local curPetData = GetInst("HomeLandDataManager"):GetCurPetData()
  if curPetData and curPetData.pet_id then
    local petDef = DefMgr:getPetDef(curPetData.pet_id, curPetData.pet_state, curPetData.pet_quality)
    local monsterDef = MonsterCsv:get(petDef.MonsterID)
    standReportEvent("616", "MINI_MY_HOMELAND_PET_DETAIL", "TrainTab", "click", {
      standby1 = tostring(curPetData.pet_id),
      standby2 = curPetData.pet_name or monsterDef.Name,
      standby3 = tostring(curPetData.pet_quality)
    })
    self:ReprotTrainBtnView()
  end
end

function PetNestCtrl:ReleaseBtn_OnClick()
  self.view:ShowCharacteristicContent(false)
  local curPetData = GetInst("HomeLandDataManager"):GetCurPetData()
  local petState = curPetData.pet_play_state
  if petState == 3 then
    ShowGameTipsWithoutFilter(GetS(41692))
  else
    local count = GetInst("HomeLandDataManager"):GetPetCount()
    if count <= 1 then
      ShowGameTipsWithoutFilter(GetS(41285))
    elseif curPetData and next(curPetData) then
      local petDef = DefMgr:getPetDef(curPetData.pet_id, curPetData.pet_state, curPetData.pet_quality)
      local monsterDef = MonsterCsv:get(petDef.MonsterID)
      MessageBox(5, GetS(41282, monsterDef.Name), function(btn)
        if btn == "right" then
          local function petCallBack(data, pet_serverid)
            self:ResqPetRelease(data, pet_serverid)
            
            self:FreePet(pet_serverid)
          end
          
          GetInst("HomeLandService"):ReqPetRelease(curPetData.pet_server_id, petCallBack)
          standReportEvent("616", "MINI_MY_HOMELAND_PET_DETAIL", "FreeSure", "click", {
            standby1 = tostring(curPetData.pet_id),
            standby2 = curPetData.pet_name or monsterDef.Name,
            standby3 = tostring(curPetData.pet_quality)
          })
        elseif btn == "left" then
          standReportEvent("616", "MINI_MY_HOMELAND_PET_DETAIL", "FreeCancel", "click", {
            standby1 = tostring(curPetData.pet_id),
            standby2 = curPetData.pet_name or monsterDef.Name,
            standby3 = tostring(curPetData.pet_quality)
          })
        end
      end)
      standReportEvent("616", "MINI_MY_HOMELAND_PET_DETAIL", "FreeSure", "view", {
        standby1 = tostring(curPetData.pet_id),
        standby2 = curPetData.pet_name or monsterDef.Name,
        standby3 = tostring(curPetData.pet_quality)
      })
      standReportEvent("616", "MINI_MY_HOMELAND_PET_DETAIL", "FreeCancel", "view", {
        standby1 = tostring(curPetData.pet_id),
        standby2 = curPetData.pet_name or monsterDef.Name,
        standby3 = tostring(curPetData.pet_quality)
      })
      getglobal("MessageBoxFrameLeftBtnName"):SetText(GetS(970))
      getglobal("MessageBoxFrameRightBtnName"):SetText(GetS(41283))
    end
  end
  local petDef = DefMgr:getPetDef(curPetData.pet_id, curPetData.pet_state, curPetData.pet_quality)
  local monsterDef = MonsterCsv:get(petDef.MonsterID)
  standReportEvent("616", "MINI_MY_HOMELAND_PET_DETAIL", "Free", "click", {
    standby1 = tostring(curPetData.pet_id),
    standby2 = curPetData.pet_name or monsterDef.Name,
    standby3 = tostring(curPetData.pet_quality)
  })
end

function PetNestCtrl:EvolutionBtn_OnClick()
  if self.useBtnClickTime + self.define.ClickBtnInterval > os.time() then
    ShowGameTips(GetS(41500))
    return
  end
  self.useBtnClickTime = os.time()
  self.view:ShowCharacteristicContent(false)
  local curPetData = GetInst("HomeLandDataManager"):GetCurPetData()
  if curPetData and next(curPetData) then
    local ItemCount = curPetData.GrowItem and #curPetData.GrowItem or 0
    local hasItem = true
    for i = 1, ItemCount do
      if curPetData.GrowItem[i].ID ~= 0 then
        local hasCount = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(curPetData.GrowItem[i].ID)
        local needCount = curPetData.GrowItem[i].Num
        if hasCount < needCount then
          hasItem = false
          break
        end
      end
    end
    local masterHomeCoin = GetInst("HomeLandDataManager"):GetMasterHomeCoin()
    if hasItem == false then
      ShowGameTipsWithoutFilter(GetS(41484), 3)
      return
    elseif curPetData.pet_exp < curPetData.GrowExp then
      ShowGameTipsWithoutFilter(GetS(41557), 3)
      return
    elseif curPetData.GrowCostType == 1 and AccountManager:getAccountData():getMiniCoin() < curPetData.GrowCostNum then
      ShowGameTipsWithoutFilter(GetS(41011), 3)
      return
    elseif curPetData.GrowCostType == 2 and masterHomeCoin < curPetData.GrowCostNum then
      ShowGameTipsWithoutFilter(GetS(41012), 3)
      return
    elseif curPetData.GrowCostType == 3 and AccountManager:getAccountData():getMiniBean() < curPetData.GrowCostNum then
      ShowGameTipsWithoutFilter(GetS(41013), 3)
      return
    elseif curPetData.GrowCostType == 4 and AccountManager:getAccountData():getADPoint() < curPetData.GrowCostNum then
      ShowGameTipsWithoutFilter(GetS(41014), 3)
      return
    end
    
    local function petCallBack(petdata)
      self:ResqPetEvolution(petdata)
    end
    
    local petDef = DefMgr:getPetDef(curPetData.pet_id, curPetData.pet_state, curPetData.pet_quality)
    local monsterDef = MonsterCsv:get(petDef.MonsterID)
    standReportEvent("616", "MINI_MY_HOMELAND_PET_DETAIL", "EvolutionButton", "click", {
      standby1 = tostring(curPetData.pet_id),
      standby2 = curPetData.pet_name or monsterDef.Name,
      standby3 = tostring(curPetData.pet_quality)
    })
    GetInst("HomeLandService"):ReqPetDevelopment(curPetData.pet_server_id, petCallBack)
  end
end

function PetNestCtrl:UpdateCurPetGroomData(curPetData)
  if curPetData and next(curPetData) then
    local resetItemCount = #curPetData.ResetItem or 0
    local resetItem = {}
    for i = 1, resetItemCount do
      if curPetData.ResetItem[i].ID ~= 0 then
        local hasCount = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(curPetData.ResetItem[i].ID)
        if hasCount ~= 0 then
          table.insert(resetItem, curPetData.ResetItem[i])
        end
      end
    end
    GetInst("PetPlayDataManager"):SetCurPetGroomData(resetItem)
  end
end

function PetNestCtrl:SelectMaterialsBtn_OnClick()
  self.view:ShowCharacteristicContent(false)
  GetInst("PetPlayDataManager"):SetMaterialsType(1)
  local curPetData = GetInst("HomeLandDataManager"):GetCurPetData()
  self:UpdateCurPetGroomData(curPetData)
  GetInst("UIManager"):Open("PetMaterials")
end

function PetNestCtrl:ReportGroomBtn(btnType)
  local btnList = {
    "TrainButton",
    "TrainAgainButton",
    "TrainSaveButton"
  }
  local curPetData = GetInst("HomeLandDataManager"):GetCurPetData()
  if curPetData and curPetData.pet_id and btnList[btnType] then
    local petDef = DefMgr:getPetDef(curPetData.pet_id, curPetData.pet_state, curPetData.pet_quality)
    local monsterDef = MonsterCsv:get(petDef.MonsterID)
    standReportEvent("616", "MINI_MY_HOMELAND_PET_DETAIL", btnList[btnType], "click", {
      standby1 = tostring(curPetData.pet_id),
      standby2 = curPetData.pet_name or monsterDef and monsterDef.Name,
      standby3 = tostring(curPetData.pet_quality)
    })
  end
end

function PetNestCtrl:GroomSuccessBtn_OnClick()
  self.view:updatePetTrainSuccess(nil)
  local data = GetInst("HomeLandDataManager"):getCurTrainPetData()
  GetInst("HomeLandDataManager"):UpdateCurPetData(data)
  local curPetData = GetInst("HomeLandDataManager"):GetCurPetData()
  self.view:ShowGroomPlane(nil)
  self.view:ShowCharacteristicContent(false)
  self.view:ShowPetAttributes(curPetData)
  self.view:ShowCurPetInfo(curPetData)
  self:PetBtnReport(nil, "TrainSureButton", true, true, true)
end

function PetNestCtrl:GroomBtn_OnClick()
  self:ReportGroomBtn(1)
  self:DoPetTrain(1)
end

function PetNestCtrl:PreGroomBtn_OnClick()
  local petTrainData = self.model:getPreTrainData()
  if petTrainData.parma_1 and petTrainData.parma_1 > 0 then
    self:PetBtnReport(nil, "TrainAgainNoButton", false, true)
    self:PetBtnReport(nil, "TrainAgainOkButton", false, true)
    MessageBox(56, GetS(101036), function(btn)
      if btn == "left" then
        self:PetBtnReport(nil, "TrainAgainNoButton", true, true, true)
      elseif btn == "right" then
        self:DoPetTrain(2)
        self:PetBtnReport(nil, "TrainAgainOkButton", true, true, true)
      end
    end)
  else
    self:DoPetTrain(2)
  end
  self:ReportGroomBtn(2)
end

function PetNestCtrl:SaveGroomBtn_OnClick()
  local petTrainData = self.model:getPreTrainData()
  if petTrainData.parma_1 and petTrainData.parma_1 < 0 then
    self:PetBtnReport(nil, "TrainSaveNoButton", false, true)
    self:PetBtnReport(nil, "TrainSaveOkButton", false, true)
    MessageBox(55, GetS(101035), function(btn)
      if btn == "left" then
        self:PetBtnReport(nil, "TrainSaveNoButton", true, true, true)
      elseif btn == "right" then
        self:DoPetTrain(3, true)
        self:PetBtnReport(nil, "TrainSaveOkButton", true, true, true)
      end
    end)
  else
    self:DoPetTrain(3, true)
  end
  self:ReportGroomBtn(3)
end

function PetNestCtrl:DoPetTrain(btnType, isSave)
  if self.useBtnClickTime + self.define.ClickBtnInterval > os.time() then
    ShowGameTips(GetS(41500))
    return
  end
  self.useBtnClickTime = os.time()
  self.view:ShowCharacteristicContent(false)
  local data = GetInst("PetPlayDataManager"):GetGroomItemData()
  if data and next(data) then
    local curPetData = GetInst("HomeLandDataManager"):GetCurPetData()
    local masterHomeCoin = GetInst("HomeLandDataManager"):GetMasterHomeCoin()
    if not isSave then
      if curPetData.ResetCostType == 1 and AccountManager:getAccountData():getMiniCoin() < curPetData.ResetCostNum then
        ShowGameTipsWithoutFilter(GetS(41011), 3)
        return
      elseif curPetData.ResetCostType == 2 and masterHomeCoin < curPetData.ResetCostNum then
        ShowGameTipsWithoutFilter(GetS(41012), 3)
        return
      elseif curPetData.ResetCostType == 3 and AccountManager:getAccountData():getMiniBean() < curPetData.ResetCostNum then
        ShowGameTipsWithoutFilter(GetS(41013), 3)
        return
      elseif curPetData.ResetCostType == 4 and AccountManager:getAccountData():getADPoint() < curPetData.ResetCostNum then
        ShowGameTipsWithoutFilter(GetS(41014), 3)
        return
      end
    end
    if curPetData and next(curPetData) then
      local itemNum = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(data.ID)
      if not isSave and itemNum < data.Num then
        ShowGameTipsWithoutFilter(GetS(41376), 3)
      else
        local function petCallBack(petdata)
          self:ResqPetGroom(petdata)
        end
        
        local iteminfo = GetInst("HomeLandDataManager"):GetBackpackItemData(data.ID)
        local goods_id = 0
        if iteminfo and 0 < #iteminfo then
          goods_id = iteminfo[1].goods_id
        end
        local action = isSave and 2 or 1
        GetInst("HomeLandService"):ReqPetGroom(curPetData.pet_server_id, goods_id, data.Num, action, petCallBack)
      end
    end
  else
    ShowGameTipsWithoutFilter(GetS(41691), 3)
  end
end

function PetNestCtrl:UpdateGroomAddMaterials(data)
  if self.define.isClientOpenHost then
    return
  end
  GetInst("PetPlayDataManager"):SetGroomItemData(data)
  self.view:UpdateGroomAddMaterials(data)
end

function PetNestCtrl:AddPetDataToPetNest(data)
  GetInst("HomeLandDataManager"):AddPetData(data)
  local petdata = GetInst("HomeLandDataManager"):GetAllPetData()
  if type(petdata) == "table" and 0 < #petdata then
    self.view:RefreshList(#petdata, self.define.PetLimit)
    local petdata = self:GetAllPetData()
    for k, v in ipairs(petdata) do
      standReportEvent("616", "MINI_MY_HOMELAND_PET_LIST", "Pet", "view", {
        standby1 = tostring(v.pet_id)
      })
    end
  end
end

function PetNestCtrl:FreePet(pet_server_id)
  HomelandCallModuleScript("HomelandPetModule", "freePet", pet_server_id)
end

function PetNestCtrl:SummonBtn_OnClick()
  local curPetData = GetInst("HomeLandDataManager"):GetCurPetData()
  if curPetData and next(curPetData) then
    local function summonpetCallBack(data)
      self:ResqSummonPet(data)
    end
    
    local petDef = DefMgr:getPetDef(curPetData.pet_id, curPetData.pet_state, curPetData.pet_quality)
    local monsterDef = MonsterCsv:get(petDef.MonsterID)
    if petDef then
      local userdata = {
        MonsterID = petDef.MonsterID,
        Serverid = curPetData.pet_server_id,
        CarryState = 3,
        Petid = curPetData.pet_id,
        PetState = curPetData.pet_state,
        PetQuality = curPetData.pet_quality,
        PetName = curPetData.pet_name or monsterDef and monsterDef.Name or ""
      }
      GetInst("HomeLandService"):ReqSummonPet(curPetData.pet_server_id, 3, summonpetCallBack, userdata)
    end
    standReportEvent("616", "MINI_MY_HOMELAND_PET_DETAIL", "Call", "click", {
      standby1 = tostring(curPetData.pet_id),
      standby2 = curPetData.pet_name or monsterDef.Name,
      standby3 = tostring(curPetData.pet_quality)
    })
    ReportEventToAppsFlyer("616", "MINI_MY_HOMELAND_PET_DETAIL", "Call", "click")
  end
end

function PetNestCtrl:CancelSummonBtn_OnClick()
  local curPetData = GetInst("HomeLandDataManager"):GetCurPetData()
  if curPetData and next(curPetData) then
    local function summonpetCallBack(data)
      self:ResqSummonPet(data)
    end
    
    local petDef = DefMgr:getPetDef(curPetData.pet_id, curPetData.pet_state, curPetData.pet_quality)
    local monsterDef = MonsterCsv:get(petDef.MonsterID)
    if petDef then
      local userdata = {
        MonsterID = 0,
        Serverid = "",
        CarryState = 0,
        Petid = curPetData.pet_id,
        PetState = curPetData.pet_state,
        PetQuality = curPetData.pet_quality
      }
      GetInst("HomeLandService"):ReqSummonPet(curPetData.pet_server_id, 0, summonpetCallBack, userdata)
    end
    standReportEvent("616", "MINI_MY_HOMELAND_PET_DETAIL", "CancelCall", "click", {
      standby1 = tostring(curPetData.pet_id),
      standby2 = curPetData.pet_name or monsterDef.Name,
      standby3 = tostring(curPetData.pet_quality)
    })
  end
end

function PetNestCtrl:CheckExploreBtn_OnClick()
  local function callback(data, explore_list)
    GetInst("UIManager"):Close(self.define.uiName)
    
    GetInst("HomeLandDataManager"):SetAllExploreMapData(data)
    GetInst("HomeLandDataManager"):SetAllExploreMapPastState(explore_list)
    local curPetData = GetInst("HomeLandDataManager"):GetCurPetData()
    GetInst("UIManager"):Open("PetExplore", {
      enterUIName = self.define.uiName,
      pet_server_id = curPetData.pet_server_id
    })
  end
  
  GetInst("HomeLandService"):ReqAllPetExploreInfo(callback)
end

function PetNestCtrl:ExploreBackBtn_OnClick()
  local function callback(data, explore_list)
    GetInst("UIManager"):Close(self.define.uiName)
    
    GetInst("HomeLandDataManager"):SetAllExploreMapData(data)
    GetInst("HomeLandDataManager"):SetAllExploreMapPastState(explore_list)
    local curPetData = GetInst("HomeLandDataManager"):GetCurPetData()
    GetInst("UIManager"):Open("PetExplore", {
      enterUIName = self.define.uiName,
      pet_server_id = curPetData.pet_server_id
    })
  end
  
  GetInst("HomeLandService"):ReqAllPetExploreInfo(callback)
end

function PetNestCtrl:RotateBtnMouseDown()
  self.rotateAngle = self.view:GetModelView():getRotateAngle()
end

function PetNestCtrl:ExamineStrBtn_OnClick()
  local curPetData = GetInst("HomeLandDataManager"):GetCurPetData()
  if curPetData.examine_state and curPetData.examine_state == 2 then
    MessageBox(4, GetS(41618), function(btn)
      if btn == "center" then
        local function call_back(ret)
          if ret and ret.ret == 0 and ret.data then
            GetInst("HomeLandDataManager"):UpdateCurPetData(ret.data)
            
            local ctrl = GetInst("UIManager"):GetCtrl("PetNest", "uiCtrlOpenList")
            if ctrl then
              ctrl.view:UpdateCurPetExamineState(ret.data.examine_state)
            end
          end
        end
        
        local url_ = g_http_common .. "/miniw/manor?act=pet_reset_examine_state&pet_server_id=" .. curPetData.pet_server_id .. "&" .. http_getS1Map()
        local session_id = get_session_id()
        local log_id = get_log_id()
        local scene_id = get_scene_id()
        url_ = url_ .. "&session_id=" .. session_id .. "&log_id=" .. log_id .. "&scene_id=" .. scene_id
        threadpool:work(function()
          ns_http.func.rpc(url_, call_back, nil, nil, true)
        end)
      end
    end)
  end
end

function PetNestCtrl:RotateBtnMouseMove()
  local posX = self.view:GetModelView():getActorPosX()
  local posY = self.view:GetModelView():getActorPosY()
  if arg1 > posX - 170 and arg1 < posX + 170 and arg2 > posY - 410 and arg2 < posY + 30 then
    local angle = (arg1 - arg3) * 1
    if 360 < angle then
      angle = angle - 360
    end
    if angle < -360 then
      angle = angle + 360
    end
    angle = angle + self.rotateAngle
    self.view:GetModelView():setRotateAngle(angle)
  end
end

function PetNestCtrl:ShowReleasePetReturnData(data)
  local rewardList = {}
  if data then
    if data.coin_items and next(data.coin_items) then
      for k, v in pairs(data.coin_items or {}) do
        table.insert(rewardList, {
          id = v.id,
          num = v.num
        })
      end
    end
    if data.playing_bag_items and next(data.playing_bag_items) then
      for k, v in pairs(data.playing_bag_items or {}) do
        table.insert(rewardList, {
          id = v.item_id,
          num = v.goods_num
        })
      end
    end
    if data.building_bag_items and next(data.building_bag_items) then
      for k, v in pairs(data.building_bag_items or {}) do
        table.insert(rewardList, {
          id = v.id,
          num = v.num
        })
      end
    end
  end
  SetGameRewardFrameInfo(GetS(41693), rewardList, "")
end

function PetNestCtrl:OnMouseEnter_PCShowEvolutionItem()
  local curPetData = GetInst("HomeLandDataManager"):GetCurPetData()
  if curPetData and next(curPetData) then
    local id = this:GetClientID()
    local itemID = curPetData.GrowItem[id].ID
    if itemID then
      SetMTipsInfo(-1, this:GetName(), true, itemID)
    end
  end
end

function PetNestCtrl:OnMouseLeave_PCShowEvolutionItem()
  HideMTipsInfo()
end

function PetNestCtrl:ShowEvolutionItemMobile_OnClick()
  local curPetData = GetInst("HomeLandDataManager"):GetCurPetData()
  if curPetData and next(curPetData) then
    local id = this:GetClientID()
    local itemID = curPetData.GrowItem[id].ID
    if itemID then
      local itemDef = ItemDefCsv:get(itemID)
      if itemDef then
        UpdateTipsFrame(itemDef.Name, 1, itemID, itemID, this:GetName())
      end
      selectCreateItemId = itemID
    end
  end
end

function PetNestCtrl:OnMouseEnter_PCShowCharacteristic()
  local id = this:GetClientID()
  if self.define.CurPetSkills[id] ~= 0 then
    if self.define.CurSkillIndex ~= id then
      self.define.CurSkillIndex = id
      self.view:ShowCharacteristicContent(true, self.define.CurPetSkills[id])
    elseif self.view:GetCharacteristicTipsIsShown() then
      self.view:ShowCharacteristicContent(false)
    else
      self.view:ShowCharacteristicContent(true, self.define.CurPetSkills[id])
    end
  end
end

function PetNestCtrl:OnMouseLeave_PCShowCharacteristic()
  self.view:ShowCharacteristicContent(false)
end

function PetNestCtrl:ShowCharacteristicMobile_OnClick()
  local id = this:GetClientID()
  if self.define.CurPetSkills[id] ~= 0 then
    if self.define.CurSkillIndex ~= id then
      self.define.CurSkillIndex = id
      self.view:ShowCharacteristicContent(true, self.define.CurPetSkills[id])
    elseif self.view:GetCharacteristicTipsIsShown() then
      self.view:ShowCharacteristicContent(false)
    else
      self.view:ShowCharacteristicContent(true, self.define.CurPetSkills[id])
    end
  end
end

function PetNestCtrl:OnMouseEnter_PCShowAttribute()
  local id = this:GetClientID()
  self.view:ShowCharacteristicContent(true, id, true)
end

function PetNestCtrl:OnMouseLeave_PCShowAttribute()
  self.view:ShowCharacteristicContent(false)
end

function PetNestCtrl:ShowAttributeMobile_OnClick()
  if self.view:GetCharacteristicTipsIsShown() then
    self.view:ShowCharacteristicContent(false)
  else
    local id = this:GetClientID()
    self.view:ShowCharacteristicContent(true, id, true)
  end
end

function PetNestCtrl:UpdateTitle()
  if self.define.isClientOpenHost then
    local nickname = ""
    local uin = GetInst("HomeLandDataManager"):GetCurVisiteHomeMapUin()
    if uin and 0 < uin then
      local friendProfile = GetInst("HomeLandDataManager"):GetProfileByUin(uin)
      if friendProfile and friendProfile.RoleInfo and friendProfile.RoleInfo.NickName then
        nickname = friendProfile.RoleInfo.NickName
      end
    end
    self.define.PetNestText[1] = GetS(42003, nickname, GetS(41259))
  else
    self.define.PetNestText[1] = GetS(41259)
  end
  self.view:SetTitle()
end

function PetNestCtrl:PetNestModifyNickName_OnClick()
  local curPetData = GetInst("HomeLandDataManager"):GetCurPetData()
  if curPetData.examine_state and curPetData.examine_state == 3 then
    ShowGameTips(GetS(20670), 3)
  else
    getglobal("PetNickModifyFrame"):Show()
  end
  local petDef = DefMgr:getPetDef(curPetData.pet_id, curPetData.pet_state, curPetData.pet_quality)
  local monsterDef = MonsterCsv:get(petDef.MonsterID)
  standReportEvent("616", "MINI_MY_HOMELAND_PET_DETAIL", "Changename", "click", {
    standby1 = tostring(curPetData.pet_id),
    standby2 = curPetData.pet_name or monsterDef.Name,
    standby3 = tostring(curPetData.pet_quality)
  })
end

function PetNestCtrl:RefreshPetTrain()
  local preTrainData = self.model:getPreTrainData()
  local curPetData = GetInst("HomeLandDataManager"):GetCurPetData()
  self.view:ShowCharacteristicContent(false)
  self.view:ShowGroomPlane(preTrainData)
  self.view:ShowPetAttributes(curPetData, preTrainData)
  self.view:ShowCurPetInfo(curPetData, preTrainData)
end

function PetNestCtrl:getPetPowerChange()
  local curPetData = GetInst("HomeLandDataManager"):GetCurPetData()
  local curTrainPetData = GetInst("HomeLandDataManager"):getCurTrainPetData()
  local isPowerLess0, isSomeLess0 = false, false
  if curPetData and curTrainPetData and curPetData.pet_power and curTrainPetData.pet_power then
    if curTrainPetData.pet_power - curPetData.pet_power < 0 then
      isPowerLess0 = true
    end
    if 0 > curTrainPetData.pet_bear_load - curPetData.pet_bear_load or 0 > curTrainPetData.pet_speed - curPetData.pet_speed or 0 > curTrainPetData.pet_stamina - curPetData.pet_stamina then
      isSomeLess0 = true
    end
  end
  return isPowerLess0, isSomeLess0
end

function PetNestCtrl:PetBtnReport(btnUi, btnName, needstandby, ignoreUi, isClick)
  if ignoreUi == true or btnUi and btnUi:IsShown() then
    local standbyTable
    if needstandby then
      local curPetData = GetInst("HomeLandDataManager"):GetCurPetData()
      if curPetData and curPetData.pet_id then
        local monsterName = ""
        local petDef = DefMgr:getPetDef(curPetData.pet_id, curPetData.pet_state, curPetData.pet_quality)
        if petDef then
          local monsterDef = MonsterCsv:get(petDef.MonsterID)
          if monsterDef then
            monsterName = monsterDef.Name
          end
        end
        standbyTable = {
          standby1 = tostring(curPetData.pet_id),
          standby2 = curPetData.pet_name or monsterName,
          standby3 = tostring(curPetData.pet_quality)
        }
      end
    end
    standReportEvent("616", "MINI_MY_HOMELAND_PET_DETAIL", btnName, isClick and "click" or "view", standbyTable)
  end
end

function PetNestCtrl:ReprotTrainBtnView()
  self:PetBtnReport(self.view.groomGroomBtn, "TrainButton", true)
  self:PetBtnReport(self.view.groomPreGroomBtn, "TrainAgainButton", false)
  self:PetBtnReport(self.view.groomSaveGroomBtn, "TrainSaveButton", false)
end

function PetNestCtrl:ResetPetTrain()
  self.model:setPreTrainData(nil)
  self:RefreshPetTrain()
end

function PetNestCtrl:ReportBtn_OnClick()
  local curPetData = self:GetCurPetData()
  if curPetData then
    local petDef = DefMgr:getPetDef(curPetData.pet_id, curPetData.pet_state, curPetData.pet_quality)
    local monsterDef = petDef and MonsterCsv:get(petDef.MonsterID) or nil
    if petDef and monsterDef then
      local petname = curPetData.examine_state and curPetData.pet_name or monsterDef.Name
      local petid = curPetData.pet_server_id
      local op_uin = GetInst("HomeLandDataManager"):GetCurVisiteHomeMapUin()
      InformControl:AddInformInfo(115, op_uin, nil, nil, GetS(10517) .. "#c1ec832" .. GetS(10558), nil, nil, nil, nil, petid, petname):SetCustom("pet"):Enqueue()
    end
  end
end

function GetPetNestCtrl()
  return PetNestCtrl
end
