local MotionVerifyCtrl = Class("MotionVerifyCtrl", ClassList.UIBaseCtrl)

function MotionVerifyCtrl:Create(param)
  return ClassList.MotionVerifyCtrl.new(param)
end

function MotionVerifyCtrl:Init(param)
  self.define.actionDef = {
    [1] = {name = "\229\188\128\229\143\145\232\128\133", creater_flag = 1},
    [2] = {
      name = "\233\157\158\229\188\128\229\143\145\232\128\133",
      creater_flag = 0
    }
  }
  self.define.single_animation_cfg = {
    [g_enum_comm.MotionType.CUSTOM] = {
      nameID = 12583,
      icon = "icon_act_default"
    },
    [g_enum_comm.MotionType.STAND] = {
      nameID = 12515,
      icon = "icon_act_walk"
    },
    [g_enum_comm.MotionType.RUN] = {
      nameID = 12516,
      icon = "icon_act_run"
    },
    [g_enum_comm.MotionType.LIE_DOWN] = {
      nameID = 12517,
      icon = "icon_act_lie"
    },
    [g_enum_comm.MotionType.SIT_DOWN] = {
      nameID = 12518,
      icon = "icon_act_set"
    },
    [g_enum_comm.MotionType.SWIMMING] = {
      nameID = 12519,
      icon = "icon_act_swim"
    },
    [g_enum_comm.MotionType.ATTACK] = {
      nameID = 12520,
      icon = "icon_act_atk"
    },
    [g_enum_comm.MotionType.DIE] = {
      nameID = 12521,
      icon = "icon_act_dead"
    },
    [g_enum_comm.MotionType.BEAR_ATTACK] = {
      nameID = 12522,
      icon = "icon_act_strike"
    },
    [g_enum_comm.MotionType.SAY_HELLO] = {
      nameID = 15250,
      iconPath = "ui/animact/icon100140.png"
    },
    [g_enum_comm.MotionType.THINK_DOWN] = {
      nameID = 15251,
      iconPath = "ui/animact/icon100162.png"
    },
    [g_enum_comm.MotionType.WEEP] = {
      nameID = 15252,
      iconPath = "ui/animact/icon100159.png"
    },
    [g_enum_comm.MotionType.GET_ANGRY] = {
      nameID = 15253,
      iconPath = "ui/animact/icon100158.png"
    },
    [g_enum_comm.MotionType.STRETCH_ONESELF] = {
      nameID = 15254,
      iconPath = "ui/animact/icon100163.png"
    },
    [g_enum_comm.MotionType.VICTORY] = {
      nameID = 15255,
      iconPath = "ui/animact/icon100155.png"
    },
    [g_enum_comm.MotionType.THANKS] = {
      nameID = 15256,
      iconPath = "ui/animact/icon100131.png"
    },
    [g_enum_comm.MotionType.LEISURE_ACTION] = {
      nameID = 15257,
      iconPath = "ui/animact/icon100130.png"
    },
    [g_enum_comm.MotionType.FALL_GROUND] = {
      nameID = 15258,
      iconPath = "ui/animact/icon100157.png"
    },
    [g_enum_comm.MotionType.POSE] = {
      nameID = 15259,
      iconPath = "ui/animact/icon100133.png"
    }
  }
  self.define.group_animation_child_type = {
    g_enum_comm.MotionType.STAND,
    g_enum_comm.MotionType.RUN,
    g_enum_comm.MotionType.LIE_DOWN,
    g_enum_comm.MotionType.SIT_DOWN,
    g_enum_comm.MotionType.SWIMMING,
    g_enum_comm.MotionType.ATTACK,
    g_enum_comm.MotionType.DIE,
    g_enum_comm.MotionType.BEAR_ATTACK,
    g_enum_comm.MotionType.SAY_HELLO,
    g_enum_comm.MotionType.THINK_DOWN,
    g_enum_comm.MotionType.WEEP,
    g_enum_comm.MotionType.GET_ANGRY,
    g_enum_comm.MotionType.STRETCH_ONESELF,
    g_enum_comm.MotionType.VICTORY,
    g_enum_comm.MotionType.THANKS,
    g_enum_comm.MotionType.LEISURE_ACTION,
    g_enum_comm.MotionType.FALL_GROUND,
    g_enum_comm.MotionType.POSE
  }
  self.define.reasonViewDef = {
    [1] = {name = "\232\137\178\230\131\133"},
    [2] = {name = "\230\148\191\230\178\187"},
    [3] = {name = "\230\154\180\229\138\155"},
    [4] = {name = "\229\164\150\230\140\130"},
    [5] = {name = "\231\155\151\229\155\190"},
    [6] = {name = "\229\185\191\229\145\138"},
    [7] = {name = "\230\172\186\232\175\136"},
    [8] = {name = "\229\133\182\229\174\131"}
  }
  self.define.VIEW_RADIUS = 5000
  self.define.MaxActionNum = 50
  self.define.IsFirstGetActionList = true
end

function MotionVerifyCtrl:Start()
  self.model:SetIncomingParam(self.param)
  self.view:ViewLayout()
  CustomMotionMgr:loadResCustomMotion()
end

function MotionVerifyCtrl:Refresh()
  local def = self.model:GetCurActionType()
  self.view:UpdateSelectView(def, true)
  self.view:UpdateModelView()
  self.view:UpdateAnimationItem()
  self.view:RefreshListView()
end

function MotionVerifyCtrl:SelectDownBtnClick()
  local def = self.model:GetCurActionType()
  self.view:UpdateSelectView(def)
end

function MotionVerifyCtrl:SelectBtnClicked()
  local id = this:GetClientID()
  if id and self.define.actionDef[id] then
    self.model:SetActionType(id)
    local def = self.model:GetCurActionType()
    self.view:UpdateSelectView(def)
  end
end

function MotionVerifyCtrl:GetActionBtnClick()
  local reviewerConfig = ARMotionCapture:GetReviewerConfig()
  local reviewer_id = reviewerConfig.reviewer_id or 0
  local curdef = self.model:GetCurActionType()
  local creater_flag = curdef.creater_flag or 0
  
  local function callback(ret)
    if ret and ret.ret == 0 then
      if not (not self.define.IsFirstGetActionList or ret.act_list) or not next(ret.act_list) then
        self:GetActionBtnClick()
      end
      if ret.act_list then
        threadpool:work(function()
          self.model:InsertAction(ret.act_list, function()
            self.view:RefreshListView()
          end)
        end)
      end
    end
    self.define.IsFirstGetActionList = false
  end
  
  local url = g_http_root_map .. "/miniw/skin/?act=fetch_act" .. "&reviewer_id=" .. reviewer_id .. "&creater_flag=" .. creater_flag .. "&num=20" .. "&" .. http_getS1Map()
  if self.define.IsFirstGetActionList then
    url = g_http_root_map .. "/miniw/skin/?act=act_fetchedsyn" .. "&reviewer_id=" .. reviewer_id .. "&" .. http_getS1Map()
  end
  ns_http.func.rpc(url, callback, nil, nil, true)
end

function MotionVerifyCtrl:DeleteBtnClick()
  local reviewerConfig = ARMotionCapture:GetReviewerConfig()
  local reviewer_id = reviewerConfig.reviewer_id or 0
  local actionList = self.model:GetActionList()
  local act_list = {}
  for k, v in pairs(actionList) do
    table.insert(act_list, v.id)
  end
  
  local function callback(ret)
    print(ret)
    if ret and ret.ret == 0 then
      self.model:ClearActionList()
      self.view:RefreshListView()
      self.view:UpdateDetailView()
    end
  end
  
  act_list = JSON:encode(act_list)
  local url = g_http_root_map .. "/miniw/skin/?act=act_release" .. "&reviewer_id=" .. reviewer_id .. "&act_list=" .. act_list .. "&" .. http_getS1Map()
  ns_http.func.rpc(url, callback, nil, nil, true)
end

function MotionVerifyCtrl:AllSelectBtnClick()
  local actionList = self.model:GetActionList()
  if not next(actionList) then
    return
  end
  self.define.isAllSelect = true
  self.model:UpdateActionData("all", "ui_Select", true)
  self.model:UpdateActionData("all", "ui_SelectTick", false)
  self.view:RefreshListView()
  self.view.banBtn:Disable()
end

function MotionVerifyCtrl:CancelBtnClick()
  local actionList = self.model:GetActionList()
  if not next(actionList) then
    return
  end
  self.define.isAllSelect = false
  self.model:UpdateActionData("all", "ui_Select", false)
  self.model:UpdateActionData("all", "ui_SelectTick", false)
  self.view:RefreshListView()
  self.view.banBtn:Enable()
end

function MotionVerifyCtrl:MotionVerifyGridTickClicked()
  local index = this:GetParentFrame():GetClientID() + 1
  local actionData = self.model:GetActionList()[index]
  self.model:UpdateActionData(index, "ui_SelectTick", not actionData.ui_SelectTick)
  actionData = self.model:GetActionList()[index]
  self.view:UpdaItemSelectView(this:GetParentFrame(), actionData)
end

function MotionVerifyCtrl:FavoriteBtnClick()
  ShowGameTipsWithoutFilter("\231\168\139\229\186\143\229\176\143\229\147\165\232\181\182\229\183\165\228\184\173\227\128\130\227\128\130\227\128\130")
end

function MotionVerifyCtrl:SearchBtnClick()
  ShowGameTipsWithoutFilter("\231\168\139\229\186\143\229\176\143\229\147\165\232\181\182\229\183\165\228\184\173\227\128\130\227\128\130\227\128\130")
end

function MotionVerifyCtrl:BanBtnClick()
  if self.define.isAllSelect then
    return
  end
  local curIndex = self.model:GetCurCheckItemIndex()
  if curIndex == 0 then
    ShowGameTipsWithoutFilter("\232\191\152\230\156\170\233\128\137\230\139\169\229\138\168\228\189\156")
    return
  end
  local code, ret = self.view:OpenSelectReasonView()
  if code == ErrorCode.OK then
    local reviewerConfig = ARMotionCapture:GetReviewerConfig()
    local reviewer_id = reviewerConfig.reviewer_id or 0
    local group_id = reviewerConfig.group_id or 0
    local actionList = self.model:GetActionList()
    ret.MotionID = actionList[curIndex].MotionID
    ret.judge = 1
    local judge_list = {
      self.model:BuildReqJudgeInfo(ret)
    }
    
    local function callback(ret)
      if ret and ret.ret == 0 and type(ret.judge_result) == "table" then
        local actionList = self.model:GetActionList() or {}
        for k, act in pairs(ret.judge_result) do
          for i, v in ipairs(actionList) do
            if v.MotionID == act.act_id and act.ret == 0 then
              self.model:DelActionInList(v.MotionID)
            end
          end
        end
        self.view:RefreshListView()
      end
    end
    
    judge_list = JSON:encode(judge_list)
    local url = g_http_root_map .. "/miniw/skin/?act=act_judge" .. "&reviewer_id=" .. reviewer_id .. "&group_id=" .. group_id .. "&judge_list=" .. judge_list .. "&" .. http_getS1Map()
    ns_http.func.rpc(url, callback, nil, nil, true)
  end
end

function MotionVerifyCtrl:InformFrameCancelBtnClick()
  self.view:CloseSelectReasonView({type = "Cancel"})
end

function MotionVerifyCtrl:InformFrameSubmitBtnClick()
  self.view:CloseSelectReasonView({type = "Submit"})
end

function MotionVerifyCtrl:InformFrameTickedClick()
  local index = this:GetClientID()
  self.view:SelectReasonTick(index)
end

function MotionVerifyCtrl:PassBtnClick()
  local reviewerConfig = ARMotionCapture:GetReviewerConfig()
  local reviewer_id = reviewerConfig.reviewer_id or 0
  local group_id = reviewerConfig.group_id or 0
  local judge_list = {}
  local actionList = self.model:GetActionList()
  if self.define.isAllSelect then
    for k, v in ipairs(actionList) do
      if v.ui_SelectTick then
        local param = {}
        param.MotionID = v.MotionID
        param.judge = 0
        table.insert(judge_list, self.model:BuildReqJudgeInfo(param))
      end
    end
  else
    local curIndex = self.model:GetCurCheckItemIndex()
    if actionList[curIndex] then
      local param = {}
      param.MotionID = actionList[curIndex].MotionID
      param.judge = 0
      table.insert(judge_list, self.model:BuildReqJudgeInfo(param))
    end
  end
  if not next(judge_list) then
    ShowGameTipsWithoutFilter("\232\191\152\230\156\170\233\128\137\230\139\169\229\138\168\228\189\156")
    return
  end
  
  local function messageBox_callback()
    local function callback(ret)
      if ret and ret.ret == 0 and type(ret.judge_result) == "table" then
        for k, act in pairs(ret.judge_result) do
          for i, v in ipairs(actionList) do
            if v.MotionID == act.act_id and act.ret == 0 then
              self.model:DelActionInList(v.MotionID)
            end
          end
        end
        self.view:RefreshListView()
      end
    end
    
    judge_list = JSON:encode(judge_list)
    local url = g_http_root_map .. "/miniw/skin/?act=act_judge" .. "&reviewer_id=" .. reviewer_id .. "&group_id=" .. group_id .. "&judge_list=" .. judge_list .. "&" .. http_getS1Map()
    ns_http.func.rpc(url, callback, nil, nil, true)
  end
  
  MessageBox(5, "\230\152\175\229\144\166\229\174\161\230\160\184\228\184\186\230\156\170\232\191\157\232\167\132", function(btn)
    if btn == "left" then
      messageBox_callback()
    end
  end)
end

function MotionVerifyCtrl:MotionVerifySubIndexFoldClick()
  if self.view.DetailFrameSubIndexFoldState then
    self.view:UnfoldAnimationIndex()
  else
    self.view:FoldAnimationIndex()
  end
end

function MotionVerifyCtrl:MotionVerifyGridTemplateClick()
  local index = this:GetClientID() + 1
  self.model:UpdateActionData(index, "ui_Check", true)
  local actionData = self.model:GetActionList()[index]
  self.view:RefreshListView()
  self.view:UpdateDetailView(actionData)
end

function MotionVerifyCtrl:CloseBtnClicked()
  self:DeleteBtnClick()
  self.model:ClearDataCache()
  GetInst("UIManager"):Close(self.define.uiName)
end

function MotionVerifyCtrl:OnRotateMouseDown()
  local modelViewData = self.model:GetModelViewData() or {}
  local viewUI = self.view.ModelView
  modelViewData.yawAngle = viewUI:getCameraYaw()
  modelViewData.pitchAngle = viewUI:getCameraPitch()
  modelViewData.cameraX, modelViewData.cameraY, modelViewData.cameraZ = viewUI:getCameraPosition(modelViewData.cameraX, modelViewData.cameraY, modelViewData.cameraZ)
  modelViewData.rotateDir = ""
  self.model:SetModelViewData(modelViewData)
end

function MotionVerifyCtrl:OnRotateMouseMove()
  if not self.view.ModelView then
    return
  end
  if arg5 == 0 then
    local viewData = self.model:GetModelViewData()
    local viewUI = self.view.ModelView
    if viewData.rotateDir == "" then
      if math.abs(arg4 - arg2) > math.abs(arg3 - arg1) then
        viewData.rotateDir = "vertical"
      elseif math.abs(arg4 - arg2) < math.abs(arg3 - arg1) then
        viewData.rotateDir = "horizontal"
      end
    end
    if viewData.rotateDir == "vertical" then
      local angleY = viewData.pitchAngle + (arg4 - arg2)
      viewUI:setCameraAngle(viewData.yawAngle, angleY, 0)
      local r = self.define.VIEW_RADIUS
      local y = math.sin(math.rad(angleY)) * r
      local tmpR = math.cos(math.rad(angleY)) * r
      local z = math.cos(math.rad(viewData.yawAngle)) * tmpR
      local x = math.sin(math.rad(viewData.yawAngle)) * tmpR
      viewUI:setCameraPosition(-x, y + 1000, -z)
    elseif viewData.rotateDir == "horizontal" then
      local angleX = viewData.yawAngle + (arg3 - arg1)
      viewUI:setCameraAngle(angleX, viewData.pitchAngle, 0)
      local r = self.define.VIEW_RADIUS
      local tmpR = math.cos(math.rad(viewData.pitchAngle)) * r
      local z = math.cos(math.rad(angleX)) * tmpR
      local x = math.sin(math.rad(angleX)) * tmpR
      viewUI:setCameraPosition(-x, viewData.cameraY, -z)
    end
  end
end

function MotionVerifyCtrl:MotionVerifyUpdateCellInfo(tableView, index)
  local cell, uiidx = tableView:dequeueCell(0)
  if not cell then
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", "MotionVerifyOperationFrameActionListViewBtn" .. uiidx, "MotionVerifyGridTemplate", "MotionVerifyOperationFrameActionListView")
    cell:Show()
  else
    cell:Show()
  end
  local actionList = self.model:GetActionList()
  self.view:UpdateCellView(cell, actionList[index + 1])
  return cell
end

function MotionVerifyCtrl:MotionVerifyGetCellCount(tableView)
  local actionList = self.model:GetActionList()
  local gridNum = #actionList
  return gridNum
end

function MotionVerifyCtrl:MotionVerifyGetCellSize(tableView, index)
  local colidx = index % 8
  return 12 + colidx * 90, 12, 78, 78
end

function MotionVerifyCtrl:MotionVerifyRecycleCell(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function MotionVerifyOperationFrameActionListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("MotionVerify"):MotionVerifyUpdateCellInfo(tableView, index)
end

function MotionVerifyOperationFrameActionListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("MotionVerify"):MotionVerifyGetCellCount(tableView)
end

function MotionVerifyOperationFrameActionListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("MotionVerify"):MotionVerifyGetCellSize(tableView, index)
end

function MotionVerifyOperationFrameActionListView_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("MotionVerify"):MotionVerifyRecycleCell(tableView, cell)
end
