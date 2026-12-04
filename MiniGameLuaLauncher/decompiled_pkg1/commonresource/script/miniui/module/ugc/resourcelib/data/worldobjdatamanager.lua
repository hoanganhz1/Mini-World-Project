local WorldObjDataManager = Class("WorldObjDataManager")
local instance

function WorldObjDataManager:GetInst()
  if instance == nil then
    instance = ClassList.WorldObjDataManager.instance()
  end
  return instance
end

local TriggerObjType = {
  [0] = "EDITOR_SELECT_OBJ_NONE",
  [1] = "EDITOR_SELECT_OBJ_AREA",
  [2] = "EDITOR_SELECT_OBJ_POS",
  [3] = "EDITOR_SELECT_OBJ_ACTOR_EGG",
  [4] = "EDITOR_SELECT_OBJ_DISPLAYBOARD",
  [5] = "EDITOR_SELECT_OBJ_ITEM",
  [6] = "EDITOR_SELECT_OBJ_DROP",
  [7] = "EDITOR_SELECT_OBJ_NODE",
  [8] = "EDITOR_SELECT_OBJ_"
}
local EDITOR_SELECT_OBJ_TYPE = {
  EDITOR_SELECT_OBJ_NONE = 0,
  EDITOR_SELECT_OBJ_BLOCK = 1,
  EDITOR_SELECT_OBJ_ACTOR = 2,
  EDITOR_SELECT_OBJ_AREA = 3,
  EDITOR_SELECT_OBJ_POS = 4,
  EDITOR_SELECT_OBJ_ACTOR_EGG = 5,
  EDITOR_SELECT_OBJ_DISPLAYBOARD = 6,
  EDITOR_SELECT_OBJ_ITEM = 7,
  EDITOR_SELECT_OBJ_DROP = 8,
  EDITOR_SELECT_OBJ_NODE = 9
}

function WorldObjDataManager:Init()
  self.m_SelectTriggerObj = nil
end

function WorldObjDataManager:LoadData()
end

function WorldObjDataManager:SetGotoView(iview)
  self.m_iview = iview
end

local tabcfg = {
  [1] = {
    classifyString = GetS(14522),
    classifyID = 1,
    addButton = 0,
    icon = "icon_area_3",
    iconup = "icon_area_2",
    icondown = "icon_area_1"
  },
  [2] = {
    classifyString = GetS(14523),
    classifyID = 2,
    addButton = 0,
    icon = "icon_pos_3",
    iconup = "icon_pos_2",
    icondown = "icon_pos_1"
  },
  [3] = {
    classifyString = GetS(14524),
    classifyID = 3,
    addButton = 0,
    iconup = "icon_actor_2",
    icondown = "icon_actor_1"
  },
  [4] = {
    classifyString = GetS(14539),
    classifyID = 4,
    addButton = 0,
    icon = "icon_display_3",
    iconup = "icon_display_2",
    icondown = "icon_display_1"
  }
}

function WorldObjDataManager:GetConfig()
  return self.m_iview and {
    tabcfg[self.m_iview]
  } or tabcfg
end

local getdatacfg = {
  [1] = {
    getcount = function()
      return TriggerObjLibMgr:getAreaCount()
    end,
    getdef = function(ix)
      return TriggerObjLibMgr:getAreaDataByIndex(ix)
    end,
    getDefByUUID = function(uuid)
      return TriggerObjLibMgr:getAreaDataByUUID(uuid)
    end,
    deleteObj = function(uuid)
      return TriggerObjLibMgr:DeleteArea(uuid)
    end,
    replace = function(uuid)
      return TriggerObjLibMgr:AreaReplace(uuid)
    end
  },
  [2] = {
    getcount = function()
      return TriggerObjLibMgr:getPositionCount()
    end,
    getdef = function(ix)
      return TriggerObjLibMgr:getPositionByIndex(ix)
    end,
    getDefByUUID = function(uuid)
      return TriggerObjLibMgr:getPositionByUUID(uuid)
    end,
    deleteObj = function(uuid)
      return TriggerObjLibMgr:DeletePosition(uuid)
    end
  },
  [3] = {
    getcount = function()
      return LivingToolMgr:getAllLivingToolNumber()
    end,
    getdef = function(ix)
      return LivingToolMgr:getLivingToolByIndex(ix - 1)
    end,
    getDefByUUID = function(uuid)
      return LivingToolMgr:getLivingTool(uuid)
    end,
    deleteObj = function(uuid)
      return LivingToolMgr:deleteLivingTool(uuid)
    end
  },
  [4] = {
    getcount = function()
      return TriggerObjLibMgr:GetDisplayBoardCount()
    end,
    getdef = function(ix)
      return TriggerObjLibMgr:GetDisplayBoardByIndex(ix - 1)
    end,
    getDefByUUID = function(uuid)
      return TriggerObjLibMgr:GetDisplayBoardByUUID(uuid)
    end,
    deleteObj = function(uuid)
      return TriggerObjLibMgr:DeleteDisplayBoard(uuid)
    end,
    replace = function(uuid)
      return TriggerObjLibMgr:ResetDisplayBoardPos(uuid)
    end
  },
  [5] = {
    getcount = function()
      return TriggerObjLibMgr:getDropItemCount()
    end,
    getdef = function(ix)
      return TriggerObjLibMgr:getDropItemByIndex(ix - 1)
    end,
    getDefByUUID = function(uuid)
      return TriggerObjLibMgr:getDropItemByUuid(uuid)
    end,
    deleteObj = function(uuid)
      return TriggerObjLibMgr:DeleteDropItem(uuid)
    end,
    setName = function(uuid, name)
      TriggerObjLibMgr:SetDropItemName(uuid, name)
    end
  }
}

function WorldObjDataManager:GetObjData(typeid)
  local data = {}
  if typeid and getdatacfg[typeid] then
    local count = getdatacfg[typeid].getcount()
    for i = 1, count do
      local def = getdatacfg[typeid].getdef(i)
      if def then
        local tab = {
          resourceName = def.name,
          uuid = def.uuid,
          typeId = typeid
        }
        table.insert(data, tab)
        if typeid == SceneEditorUIDef.OBJTYPE.ACTOR_EGG then
          tab.itemType = def.monsterid
        elseif typeid == SceneEditorUIDef.OBJTYPE.ITEM then
          tab.itemType = def.itemid
        end
      end
    end
  end
  return data
end

function WorldObjDataManager:SetCurMenuSelectObj(obj)
  self.m_SelectTriggerObj = obj
end

function WorldObjDataManager:GetCurMenuSelectObj()
  return self.m_SelectTriggerObj
end

function WorldObjDataManager:SetComponentMenuData(data)
  self.m_componentData = data
end

function WorldObjDataManager:GetComponentMenuData()
  return self.m_componentData
end

function WorldObjDataManager:SetCuritemSelectObj(obj, select, isMulti)
  isMulti = isMulti or false
  if obj.menuType == SceneEditorUIDef.OBJTYPE.NODE then
    local actor = CurWorld:getActorMgr():findActorByWID(obj.instanceid or 0)
    if actor then
      if select then
        ClientGameMgr:getCurGame():SetCurSelectTriggerObj(EDITOR_SELECT_OBJ_TYPE.EDITOR_SELECT_OBJ_NODE, obj.instanceid, isMulti)
      end
    else
      ClientGameMgr:getCurGame():SetCurSelectTriggerObj(-1, 0)
      local proj = GetInst("SceneProjectMgr"):GetCurProject()
      if proj then
        local node = proj:GetNodeByInstanceId(obj.instanceid)
        if node then
          local pos = node:GetLocalPosition()
          if 0 <= pos.y then
            self:GotoObjPos({
              x = pos.x * 0.01,
              y = pos.y * 0.01,
              z = pos.z * 0.01
            })
          end
        end
      end
      local actor = CurWorld:getActorMgr():findActorByWID(obj.instanceid or 0)
      if actor and select then
        ClientGameMgr:getCurGame():SetCurSelectTriggerObj(EDITOR_SELECT_OBJ_TYPE.EDITOR_SELECT_OBJ_NODE, obj.instanceid, isMulti)
      end
    end
    self:AdjustPlayerPos()
  else
    local status = TriggerObjLibMgr:getShowEffectState()
    if not status then
      return
    end
    if obj and ClientGameMgr:getCurGame():getName() == "UGCModeGame" then
      local type = math.floor(obj.uuid / 10000000)
      local def = getdatacfg[type].getDefByUUID(obj.uuid)
      if def then
        local itype = EDITOR_SELECT_OBJ_TYPE[TriggerObjType[type]]
        if select then
          ClientGameMgr:getCurGame():SetCurSelectTriggerObj(itype, obj.uuid)
        end
        self:AdjustPlayerPos()
      end
    end
  end
end

function WorldObjDataManager:TriggerObjRename(objname)
  if not self.m_SelectTriggerObj and objname and objname ~= "" then
    return
  end
  local data = {}
  if self.m_SelectTriggerObj.menuType and self.m_SelectTriggerObj.menuType == 7 then
    local proj = GetInst("SceneProjectMgr"):GetCurProject()
    if proj then
      local node = proj:GetNodeByInstanceId(self.m_SelectTriggerObj.instanceid)
      if node then
        local curCmd = ClassList.SceneTreeCmdNodeRename.new({
          id = self.m_SelectTriggerObj.instanceid,
          uuid = self.m_SelectTriggerObj.uuid,
          newName = objname,
          oldName = node:GetName()
        })
        GetInst("SceneEditorCmdManager"):AddCmd(curCmd)
        node:SetName(objname)
      end
    end
    data.uuid = self.m_SelectTriggerObj.uuid
    data.instanceid = self.m_SelectTriggerObj.instanceid
    data.resourceName = objname
    self:SetCurMenuSelectObj(nil)
    return data
  end
  local type = math.floor(self.m_SelectTriggerObj.uuid / 10000000)
  if getdatacfg[type] then
    local def = getdatacfg[type].getDefByUUID(self.m_SelectTriggerObj.uuid)
    if def then
      def.name = objname
      if getdatacfg[type].setName then
        getdatacfg[type].setName(self.m_SelectTriggerObj.uuid, objname)
      end
      data.uuid = self.m_SelectTriggerObj.uuid
      data.resourceName = objname
      TriggerObjLibMgr:SaveByType(type)
    end
  end
  self:SetCurMenuSelectObj(nil)
  return data
end

function WorldObjDataManager:TriggerObjModify()
  if not self.m_SelectTriggerObj then
    return
  end
  local type = math.floor(self.m_SelectTriggerObj.uuid / 10000000)
  if getdatacfg[type] and getdatacfg[type].replace then
    getdatacfg[type].replace(self.m_SelectTriggerObj.uuid)
  end
  self:SetCurMenuSelectObj(nil)
end

function WorldObjDataManager:TriggerObjDelete()
  if not self.m_SelectTriggerObj then
    return
  end
  self.m_SelectTriggerObj.type = self.m_SelectTriggerObj.menuType == 7 and "emptyNode" or "none"
  if self.m_SelectTriggerObj.menuType == 7 then
    self.m_SelectTriggerObj.fromMenu = true
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.objectOperate.obj_operate_delete, self.m_SelectTriggerObj)
    ClientGameMgr:getCurGame():SetCurSelectTriggerObj(-1, 0)
    self:SetCurMenuSelectObj(nil)
    return
  end
  local type = math.floor(self.m_SelectTriggerObj.uuid / 10000000)
  if getdatacfg[type] then
    local def = getdatacfg[type].getDefByUUID(self.m_SelectTriggerObj.uuid)
    if def then
      getdatacfg[type].deleteObj(self.m_SelectTriggerObj.uuid)
      TriggerObjLibMgr:SaveByType(type)
      GetInst("UGCCommon"):UGCStandReportEvent("5008", "OBJECTLIST_CARD", "Delete", "click", {standby2 = type})
    end
  end
  ClientGameMgr:getCurGame():SetCurSelectTriggerObj(-1, 0)
  self:SetCurMenuSelectObj(nil)
end

function WorldObjDataManager:CreateTriggerObj(type)
  if ClientGameMgr:getCurGame():getName() == "UGCModeGame" then
    local itype = EDITOR_SELECT_OBJ_TYPE[TriggerObjType[type]]
    ClientGameMgr:getCurGame():CreateTriggerObj(itype)
  end
end

function WorldObjDataManager:AddSelectFilterType(type, isClear)
  if ClientGameMgr:getCurGame():getName() == "UGCModeGame" then
    if isClear then
      ClientGameMgr:getCurGame():ClearAllSelectFilterType()
    end
    local itype = EDITOR_SELECT_OBJ_TYPE[TriggerObjType[type]]
    ClientGameMgr:getCurGame():AddSelectFilterType(itype)
  end
end

function WorldObjDataManager:SetShowEffectState(isVisible, itemType)
  TriggerObjLibMgr:setShowEffectState(isVisible, itemType)
end

function WorldObjDataManager:GotoObjPos(blockpos)
  local x, y, z = CurMainPlayer:getPosition(0, 0, 0)
  x = x * 0.01
  y = y * 0.01
  z = z * 0.01
  local tx = blockpos.x
  local ty = blockpos.y + 4
  local tz = 0 < blockpos.z - z and blockpos.z - 4 or blockpos.z + 4
  local yaw = 0 < blockpos.z - z and 0 or 180
  CurMainPlayer:setPosition(tx * 100, ty * 100, tz * 100)
  CurMainPlayer:setCameraRotate(yaw, 45, 1)
end

function WorldObjDataManager:GotoDisplayboardPos(blockpos, direction)
  local x, y, z = CurMainPlayer:getPosition(0, 0, 0)
  x = x * 0.01
  y = y * 0.01
  z = z * 0.01
  local tx = blockpos.x
  local ty = blockpos.y + 4
  local tz = 0 > direction.z and blockpos.z - 4 or blockpos.z + 4
  local yaw = 0 > direction.z and 0 or 180
  CurMainPlayer:setPosition(tx * 100, ty * 100, tz * 100)
  CurMainPlayer:setCameraRotate(yaw, 45, 1)
end

function WorldObjDataManager:GotoEntityPos(objid)
  local actor = CurWorld:getActorMgr():findActorByWID(objid or 0)
  if actor then
    local pos = actor:getPosition()
    if 0 <= pos.y then
      self:GotoObjPos({
        x = pos.x * 0.01,
        y = pos.y * 0.01,
        z = pos.z * 0.01
      })
    end
  end
end

function WorldObjDataManager:AdjustPlayerPos()
  if ClientGameMgr:getCurGame():getName() == "UGCModeGame" then
    local count = ClientGameMgr:getCurGame():GetTotalSelectCount()
    if count <= 0 then
      return
    end
    local size = ClientGameMgr:getCurGame():GetSelectBoundSize()
    size.x = size.x * 0.5
    size.y = size.y * 0.5
    size.z = size.z * 0.5
    local center = ClientGameMgr:getCurGame():GetSelectBoundCnter()
    local lookDir = CurMainPlayer:getLookDir()
    local delta = 1 / math.sqrt(lookDir.x * lookDir.x + lookDir.y * lookDir.y + lookDir.z * lookDir.z)
    local x = lookDir.x * delta
    local y = lookDir.y * delta
    local z = lookDir.z * delta
    local lenth = math.sqrt(size.x * size.x + size.y * size.y)
    lenth = math.sqrt(lenth * lenth + size.z * size.z)
    lenth = lenth * 1.5 + 450
    local newPos = {
      x = center.x - x * lenth,
      y = center.y - y * lenth,
      z = center.z - z * lenth
    }
    CurMainPlayer:setPosition(newPos.x, newPos.y, newPos.z)
  end
end
