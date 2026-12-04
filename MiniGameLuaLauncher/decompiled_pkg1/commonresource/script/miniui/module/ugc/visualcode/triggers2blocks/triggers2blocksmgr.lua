local Triggers2BlocksMgr = ClassEx("Triggers2BlocksMgr")
local instance

function Triggers2BlocksMgr:GetInst()
  if instance == nil then
    instance = ClassList.Triggers2BlocksMgr.instance()
  end
  return instance
end

local SpcEnumTransfromID = {
  [240001] = 40003,
  [240002] = 40004,
  [310001] = 40005,
  [410001] = 40006,
  [340001] = 40007,
  [340002] = 40008,
  [260002] = 40009,
  [260003] = 40010,
  [400001] = 40011,
  [430001] = 40012,
  [510001] = 40013,
  [520002] = 40014,
  [550001] = 40015,
  [520001] = 40016,
  [570001] = 40017,
  [360001] = 40018,
  [450001] = 40019,
  [460001] = 40020,
  [470001] = 40021,
  [250001] = 60009,
  [250002] = 60010,
  [300001] = 80006,
  [300002] = 80007,
  [440001] = 80008,
  [440002] = 80009,
  [300004] = 80010,
  [440003] = 80011,
  [270001] = 90014,
  [280001] = 90015,
  [290001] = 90016,
  [480001] = 90017,
  [270002] = 90018
}
local SpcFunctionTransfromID = {
  [10013] = 2100002,
  [10014] = 2010001,
  [10023] = 2100003,
  [20017] = 2010019,
  [20018] = 2010020,
  [20020] = 2010021,
  [20021] = 2010018,
  [40002] = 2040004,
  [50008] = 2040005,
  [50009] = 2040007,
  [50010] = 2040008,
  [50011] = 2040009,
  [70007] = 2060005,
  [70008] = 2060004,
  [70009] = 2060003,
  [70010] = 2060007,
  [70011] = 2060008,
  [90005] = 2080003,
  [90006] = 2080002,
  [90007] = 2080004,
  [100003] = 2020003,
  [100004] = 2090002,
  [2010014] = 2100002,
  [2010015] = 2100002,
  [2010016] = 2100002,
  [2010017] = 2100002
}
local VarDatacfg = {
  [1018] = {
    sortid = 3,
    titleIdx = 4,
    isgroup = false,
    checktype = 17
  },
  [1019] = {
    sortid = 3,
    titleIdx = 4,
    isgroup = true,
    checktype = 18
  },
  [1031] = {
    sortid = 4,
    titleIdx = 3,
    isgroup = false,
    checktype = 30
  },
  [1033] = {
    sortid = 4,
    titleIdx = 3,
    isgroup = true,
    checktype = 32
  },
  [1025] = {
    sortid = 5,
    titleIdx = 9,
    isgroup = false,
    checktype = 24
  },
  [1067] = {
    sortid = 5,
    titleIdx = 9,
    isgroup = true,
    checktype = 66
  },
  [1028] = {
    sortid = 6,
    titleIdx = 10,
    isgroup = false,
    checktype = 27
  },
  [1068] = {
    sortid = 6,
    titleIdx = 10,
    isgroup = true,
    checktype = 67
  },
  [1040] = {
    sortid = 12,
    titleIdx = 12,
    isgroup = false,
    checktype = 39
  },
  [1070] = {
    sortid = 12,
    titleIdx = 12,
    isgroup = true,
    checktype = 69
  },
  [1045] = {
    sortid = 14,
    titleIdx = 11,
    isgroup = false,
    checktype = 44
  },
  [1071] = {
    sortid = 14,
    titleIdx = 11,
    isgroup = true,
    checktype = 70
  },
  [1001] = {
    sortid = 21,
    titleIdx = 6,
    isgroup = false,
    checktype = 2
  },
  [1063] = {
    sortid = 21,
    titleIdx = 6,
    isgroup = true,
    checktype = 62
  },
  [1002] = {
    sortid = 22,
    titleIdx = 5,
    isgroup = false,
    checktype = 3
  },
  [1062] = {
    sortid = 22,
    titleIdx = 5,
    isgroup = true,
    checktype = 61
  },
  [1005] = {
    sortid = 23,
    titleIdx = 1,
    isgroup = false,
    checktype = 6
  },
  [1064] = {
    sortid = 23,
    titleIdx = 1,
    isgroup = true,
    checktype = 63
  },
  [1010] = {
    sortid = 24,
    titleIdx = 2,
    isgroup = false,
    checktype = 11
  },
  [1065] = {
    sortid = 24,
    titleIdx = 2,
    isgroup = true,
    checktype = 64
  },
  [1014] = {
    sortid = 25,
    titleIdx = 7,
    isgroup = false,
    checktype = 13
  },
  [1066] = {
    sortid = 25,
    titleIdx = 7,
    isgroup = true,
    checktype = 65
  },
  [1032] = {
    sortid = 26,
    titleIdx = 8,
    isgroup = false,
    checktype = 31
  },
  [1069] = {
    sortid = 26,
    titleIdx = 8,
    isgroup = true,
    checktype = 68
  },
  [1084] = {
    sortid = 27,
    titleIdx = 13,
    isgroup = false,
    checktype = 83
  },
  [1085] = {
    sortid = 28,
    titleIdx = 14,
    isgroup = false,
    checktype = 84
  },
  [1050] = {
    sortid = 28,
    titleIdx = 14,
    isgroup = false,
    checktype = 49
  }
}
local BlockParamChange = {
  [3050014] = {
    2,
    1,
    3
  }
}
local BlockParamCount = {
  [2090003] = {
    {2, 3},
    2,
    "_Append2EnumSwitch"
  }
}

function Triggers2BlocksMgr:Init(param)
  self.m_blockUseEvent = {}
  GetInst("CsvConfig"):LoadAllCsv()
end

function Triggers2BlocksMgr:_MakeWorkActor(owid, sstype)
  local vcActorMgr = GetInst("VCActorMgr")
  local uin = ScriptSupportCtrl:getMini()
  if not ClientCurGame:isInGame() then
    vcActorMgr:EnterWorld(owid, uin)
  end
  local vcActorId = ScriptSupportSetting:typeToName(sstype)
  if sstype.modpacketid and sstype.modpacketid ~= "" then
    vcActorId = "p_" .. vcActorId
  end
  local actorPath = ""
  if sstype.name == "game" then
    actorPath = ""
  elseif sstype.name == "coustomui" then
    actorPath = "customui/userdefault/" .. (sstype.require.coustomuiid or "0")
  elseif sstype.modpacketid and sstype.modpacketid ~= "" then
    actorPath = "modpkg/user_1_" .. sstype.modpacketid
  end
  local actor = vcActorMgr:GetActorById(actorPath, vcActorId)
  actor = actor or vcActorMgr:CreateActor(actorPath, vcActorId)
  vcActorMgr:SelectActor(actorPath, actor.id, sstype)
  return actor
end

function Triggers2BlocksMgr:_MakeMainWorkSpace(actor, cfg)
  actor:SelectWorkspace(cfg.id)
  return GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
end

function Triggers2BlocksMgr:_SaveWorkSpace()
  local function save()
    GetInst("VCWorkSpaceMgr"):OnDetachedWorkspace(false)
    
    GetInst("VCTriggerMgr"):Save()
  end
  
  local ret, errstr = pcall(save)
  if not ret then
    print("error : ", errstr)
  end
  return ret
end

function Triggers2BlocksMgr:_MakeTriggerBlock(name)
  local cfg = {
    type = "trigger_block",
    blockType = 8,
    UISetName = name or "\232\167\166\229\143\145\229\153\1681",
    children = {
      event = {},
      condition = {},
      action = {}
    }
  }
  local curblock = GetInst("VCWorkSpaceMgr"):GetMainWorkspace():CreateTriggerBlock(cfg, nil, name)
  return curblock
end

function Triggers2BlocksMgr:_MakeBlock(cfg)
  local curblock = GetInst("VCWorkSpaceMgr"):GetMainWorkspace():CreateTopBlock(cfg)
  return curblock
end

function Triggers2BlocksMgr:WorkTriggerDir(owid, srcdir, uin, modpacketid)
  local success = false
  local outlist = ScriptSupportCtrl:findFromDir(srcdir)
  if not outlist then
    return success
  end
  for _, findinfo in ipairs(outlist) do
    if findinfo.isdir then
      local dirname = findinfo.name
      if string.find(dirname, "type_2") then
        self.m_blockUseEvent = {}
        local trigger2block = {}
        local sstype = ScriptSupportSetting:nameToType(dirname)
        if modpacketid and modpacketid ~= "" then
          sstype.modpacketid = modpacketid
        end
        local defaultGroup = GetS(13010) .. "1"
        local datalist = ScriptSupportCtrl:getScriptList(owid, sstype, defaultGroup)
        if datalist and 0 < #datalist then
          local actor
          local curspcid = ""
          for k, v in pairs(datalist) do
            if v and 0 < #v then
              actor = actor or self:_MakeWorkActor(owid, sstype)
              if not actor then
                print("convert fail actor is nil")
                return success
              end
              actor.uin = uin
              local bconvert = false
              local workespacecfg = actor:CreateWorkspace(true)
              local workspace = self:_MakeMainWorkSpace(actor, workespacecfg)
              if not workspace then
                print("convert fail workspace is nil")
                return success
              end
              workspace.uin = uin
              actor:SetWorkspaceName(workspace:GetId(), v.groupname)
              actor:SetWorkspaceModifyTime(workspace:GetId(), 0)
              local activ = false
              for i = #v, 1, -1 do
                if v[i] and type(v[i]) == "table" then
                  local j = v[i]
                  bconvert = true
                  local curtrigger = self:_MakeTriggerBlock(j.title)
                  if not curtrigger then
                    print("convert fail curtrigger is nil")
                    return success
                  end
                  trigger2block[j.triggerid] = {
                    curtrigger.id,
                    workspace:GetId()
                  }
                  curtrigger:SetSwitch(j.toggle)
                  if j.toggle then
                    activ = true
                  end
                  success = self:TransitionTrigger(workspace, curtrigger, j)
                  if not success then
                    print("convert fail block ")
                  end
                  curtrigger:SetPos(0, i * 3)
                end
              end
              workspace:SetActivate(activ)
              curspcid = workspace:GetId()
              if bconvert then
                gFunc_deleteStdioDir(srcdir .. "/" .. dirname)
              end
            end
          end
          if actor then
            local tmspace
            for k, v in pairs(self.m_blockUseEvent) do
              if curspcid ~= v.spaceid then
                curspcid = v.spaceid
                actor:SelectWorkspace(curspcid)
              end
              tmspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
              if tmspace and trigger2block[v.triggerid] then
                if v.isgroup then
                  tmspace:SetBlockValue(v.curid, trigger2block[v.triggerid][2], nil, 2)
                else
                  tmspace:SetBlockValue(v.curid, trigger2block[v.triggerid][1], nil, 2)
                end
              end
            end
          end
          if not ClientCurGame:isInGame() then
            GetInst("VCActorMgr"):LeaveWorld()
          else
            actor:Save()
          end
        end
      end
    end
  end
  return true
end

function Triggers2BlocksMgr:Convert(owid)
  owid = owid or ScriptSupportCtrl:getCurOwid()
  owid = tonumber(owid)
  if not owid then
    return
  end
  ScriptSupportCtrl:SetConvertMode(true)
  local uin = AccountManager:getUin()
  local srcdir = "data/w" .. tostring(owid) .. "/ss/trigger"
  local ret = self:WorkTriggerDir(owid, srcdir, uin)
  if not ret then
    ScriptSupportCtrl:SetConvertMode(false)
    return false
  end
  srcdir = "data/w" .. tostring(owid) .. "/customui/userdefault"
  local outlist = ScriptSupportCtrl:findFromDir(srcdir)
  if outlist then
    for _, findinfo in ipairs(outlist) do
      if findinfo.isdir then
        local ret = self:WorkTriggerDir(owid, srcdir .. "/" .. findinfo.name .. "/ss/trigger", uin)
        if not ret then
          ScriptSupportCtrl:SetConvertMode(false)
          return false
        end
      end
    end
  end
  srcdir = "data/w" .. tostring(owid) .. "/modpkg"
  local outlist = ScriptSupportCtrl:findFromDir(srcdir)
  if outlist then
    for _, findinfo in ipairs(outlist) do
      if findinfo.isdir then
        local ret, content = ModMgr:readModJsonFileByPath(srcdir .. "/" .. findinfo.name .. "/pack_manifest.json", true)
        if ret and content ~= "" then
          local jstab = json2table(content)
          if jstab then
            local bedit = false
            local mobuin = jstab.authoruin or 0
            if jstab.open_edit ~= nil then
              if type(jstab.open_edit) == "boolean" then
                bedit = jstab.open_edit
              else
                bedit = true
              end
            end
            if bedit or mobuin == uin then
              local ret = self:WorkTriggerDir(owid, srcdir .. "/" .. findinfo.name .. "/ss/trigger", mobuin, jstab.uuid)
              if not ret then
                ScriptSupportCtrl:SetConvertMode(false)
                return false
              end
            end
          end
        end
      end
    end
  end
  ScriptSupportCtrl:SetConvertMode(false)
end

function Triggers2BlocksMgr:ConvertImportRes(owid, pkguuid)
  if not (owid and owid ~= 0 and pkguuid) or pkguuid == "" then
    return
  end
  if UIProjectLibMgr and UIProjectLibMgr.GetProjcet and UIProjectLibMgr:GetProjcet(1, pkguuid) then
    ScriptSupportCtrl:SetConvertMode(true)
    local srcdir = "data/w" .. tostring(owid) .. "/customui/userdefault"
    local outlist = ScriptSupportCtrl:findFromDir(srcdir)
    if outlist then
      local uin = AccountManager:getUin()
      for _, findinfo in ipairs(outlist) do
        if findinfo.isdir then
          local ret = self:WorkTriggerDir(owid, srcdir .. "/" .. findinfo.name .. "/ss/trigger", uin)
          if not ret then
            ScriptSupportCtrl:SetConvertMode(false)
            return false
          end
        end
      end
    end
    ScriptSupportCtrl:SetConvertMode(false)
  else
    local gamemod = ModMgr:getModByUUID(pkguuid)
    if gamemod then
      local uin = WorldMgr and WorldMgr:getWorldOwnerUin() or AccountManager:getUin()
      local canoper = gamemod:GetOpenedit()
      if not canoper and not gamemod:GetAuthorUin() ~= uin then
        return false
      end
      ScriptSupportCtrl:SetConvertMode(true)
      local srcdir = "data/w" .. tostring(owid) .. "/modpkg/user_1_" .. pkguuid .. "/ss/trigger"
      local ret = self:WorkTriggerDir(owid, srcdir, gamemod:GetAuthorUin(), pkguuid)
      ScriptSupportCtrl:SetConvertMode(false)
      return ret
    end
  end
end

function Triggers2BlocksMgr:ReCoverCheckModpkg(owid, pkguuid)
  if not (owid and owid ~= 0 and pkguuid) or pkguuid == "" then
    return
  end
  local srcdir = "data/w" .. owid .. "/modpkg/user_1_" .. pkguuid .. "/visualcode/actor/"
  local outlist = ScriptSupportCtrl:findFromDir(srcdir)
  local bloaddata = false
  local BoardCastIDS = {}
  for i = #outlist, 1, -1 do
    local outinfo = outlist[i]
    if outinfo.isdir then
      local ix1, ix2 = string.find(outinfo.name, "_")
      if ix2 then
        local l = string.sub(outinfo.name, 1, ix2 - 1)
        if not l or l == "p" then
        elseif l == pkguuid then
          if not bloaddata then
            GetInst("VCGenerateCode"):LoadLuaMethod()
          end
          l = string.sub(outinfo.name, ix2 + 1)
          local sstypeDst = ScriptSupportSetting:nameToType(l)
          local newactorid = ScriptSupportSetting:typeToName(sstypeDst)
          newactorid = "p_" .. newactorid
          local dirpath = srcdir .. outinfo.name
          local dstdir = srcdir .. newactorid
          GetInst("VCActorMgr"):CopyActorToDir(dirpath, dstdir, newactorid, sstypeDst, BoardCastIDS)
          GetInst("UgcFileSystem"):DeleteDir(dirpath)
        end
      end
    end
  end
  if next(BoardCastIDS) then
    local dstfilepath = "data/w" .. owid .. "/modpkg/user_1_" .. pkguuid .. "/visualcode/custommsg.db"
    local json = GetInst("VCBlockMgr"):ReadFile(dstfilepath)
    for oid, newid in pairs(BoardCastIDS) do
      json = string.gsub(json, string.gsub(oid, "%-", "%\\%-"), newid)
    end
    GetInst("VCBlockMgr"):SaveFile(dstfilepath, json)
  end
  if bloaddata then
    GetInst("VCGenerateCode"):UnRegisterGenMethod()
  end
end

function Triggers2BlocksMgr:TransitionTrigger(workspace, curblock, data)
  local success = false
  if curblock then
    local curtirggerid = curblock.id
    for k, v in pairs(data.event) do
      local factorid = v.factor
      if factorid and SpcFunctionTransfromID[factorid] then
        factorid = SpcFunctionTransfromID[factorid]
      end
      local event = self:Transition2Block(factorid)
      if event then
        workspace:PlugToTrigger(curtirggerid, event.id, "event", k)
        local active = v.toggle
        if active == nil then
          active = true
        end
        event:SetSwitch(active)
        workspace:SetTriggerBlockChildActivate(curtirggerid, "event", k, active)
        if #v.param > 0 then
          success = self:TransitionBlockParam(workspace, event.messages[1].args, v.param, factorid)
          if not success then
            print("convert fail event ")
            return success
          end
        end
      end
    end
    for k, v in pairs(data.condition) do
      local factorid = v.factor
      if factorid and SpcFunctionTransfromID[factorid] then
        factorid = SpcFunctionTransfromID[factorid]
      end
      local condition = self:Transition2Block(factorid)
      if condition then
        workspace:PlugToTrigger(curtirggerid, condition.id, "condition", k)
        local active = v.toggle
        if active == nil then
          active = true
        end
        condition:SetSwitch(active)
        workspace:SetTriggerBlockChildActivate(curtirggerid, "condition", k, active)
        success = self:TransitionBlockParam(workspace, condition.messages[1].args, v.param, factorid)
        if not success then
          print("convert fail condition ")
          return success
        end
      end
    end
    for k, v in pairs(data.action) do
      local factorid = v.factor
      if factorid and SpcFunctionTransfromID[factorid] then
        factorid = SpcFunctionTransfromID[factorid]
      end
      local action = self:Transition2Block(factorid)
      if action then
        workspace:PlugToTrigger(curtirggerid, action.id, "action", k)
        local active = v.toggle
        if active == nil then
          active = true
        end
        action:SetSwitch(active)
        workspace:SetTriggerBlockChildActivate(curtirggerid, "action", k, active)
        success = self:TransitionBlockParam(workspace, action.messages[1].args, v.param, factorid)
        if not success then
          print("convert fail action ")
          return success
        end
      end
    end
  end
  return true
end

function Triggers2BlocksMgr:_GetBlockDef(csvname, id)
  local def = GetInst("CsvConfig"):GetOneLineById(csvname, id)
  if def then
    return GetInst("VCBlockCfgMgr"):CsvToBlocklyDef(def)
  end
end

function Triggers2BlocksMgr:Transition2Block(factor)
  local csvDef = self:_GetBlockDef("CodeBlockConfig", factor)
  if csvDef then
    return self:_MakeBlock(csvDef)
  else
    print(factor)
  end
end

function Triggers2BlocksMgr:TransitionBlockParam(workspace, args, param, parantfactor)
  local success = false
  if not param or #param == 0 then
    return success
  end
  local finish = false
  for i = 1, #param do
    local sm = param[i]
    local argix = i
    if parantfactor and BlockParamChange[parantfactor] and BlockParamChange[parantfactor][i] then
      argix = BlockParamChange[parantfactor][i]
    end
    if parantfactor and BlockParamCount[parantfactor] and BlockParamCount[parantfactor][1][1] == i then
      finish = true
      local tdata = BlockParamCount[parantfactor]
      argix = tdata[2]
      local ok, def = pcall(self[tdata[3]], self, param[tdata[1][1]], param[tdata[1][2]])
      if ok then
        sm = def
      else
        print("convert fail BlockParamCount ", param[tdata[1][1]], param[tdata[1][2]])
        return success
      end
    end
    local arg = args[argix]
    if sm and arg then
      local typesm = type(sm)
      if typesm == "table" then
        if sm.factor then
          if sm.factor == ScriptSupportTrigger.enumFactorID then
            local enumid = sm.param
            if SpcEnumTransfromID[enumid] then
              enumid = SpcEnumTransfromID[enumid]
              local tmBlock = self:Transition2Block(enumid)
              if tmBlock then
                workspace:BlockPlugRow(tmBlock.id, arg.id)
                if tmBlock.messages[1].args then
                  success = self:TransitionBlockParam(workspace, tmBlock.messages[1].args, sm.param, sm.factor)
                  if not success then
                    print("convert fail TransitionBlockParam ", tmBlock.messages[1].args, sm.param, sm.factor)
                    return success
                  end
                end
              else
                print("convert fail enumid ", sm.param)
                return success
              end
            else
              local value = self:_TransfromEnum(sm)
              if value then
                if arg.innerBlock then
                  local inerid = arg.innerBlock.id
                  workspace:BlockUnPlugRow(inerid)
                  workspace:DeleteBlockById(inerid)
                end
                local data = GetInst("VisualCodeDataManager"):GetParamInfo(sm.paramtype, 5, value) or {}
                if data.param == nil then
                  workspace:SetBlockValue(arg.id, value, nil, 5)
                else
                  workspace:SetBlockValue(arg.id, data.param, value, 5)
                end
              else
                print("convert fail _TransfromEnum1 value ", value)
              end
            end
          elseif sm.factor == ScriptSupportTrigger.resourceFactorID then
            local value = self:_TransfromResource(sm)
            if value then
              if arg.innerBlock then
                local inerid = arg.innerBlock.id
                workspace:BlockUnPlugRow(inerid)
                workspace:DeleteBlockById(inerid)
              end
              workspace:SetBlockValue(arg.id, value, nil, 2)
            else
              print("convert fail _TransfromResource value ", value)
            end
          elseif sm.factor == ScriptSupportTrigger.varFactorID then
            local scope = math.modf(sm.param / 100000000)
            local temp1 = math.fmod(sm.param, 100000000)
            local vtype = math.modf(temp1 / 10000)
            local blockCfg = GetInst("VisualCodeCreater"):GetCustomVarBlockCfg(sm.param, VarDatacfg[vtype].checktype, scope == 2)
            if blockCfg then
              if arg.innerBlock then
                local inerid = arg.innerBlock.id
                workspace:BlockUnPlugRow(inerid)
                workspace:DeleteBlockById(inerid)
              end
              local tmBlock = self:_MakeBlock(blockCfg)
              if tmBlock then
                workspace:BlockPlugRow(tmBlock.id, arg.id)
              end
            else
              print("convert fail varlibry ", sm.param, VarDatacfg[vtype].checktype, scope)
            end
          elseif sm.factor == ScriptSupportTrigger.objFactorID then
            if arg.innerBlock then
              local inerid = arg.innerBlock.id
              workspace:BlockUnPlugRow(inerid)
              workspace:DeleteBlockById(inerid)
            end
            local value = self:_TransfromObject(sm)
            if value then
              if arg.innerBlock then
                local inerid = arg.innerBlock.id
                workspace:BlockUnPlugRow(inerid)
                workspace:DeleteBlockById(inerid)
              end
              workspace:SetBlockValue(arg.id, value, nil, 7)
            else
              print("convert fail _TransfromObject ", sm)
            end
          elseif sm.factor == ScriptSupportTrigger.triggerFactorID then
            local triggers = self:_TransfromInput(sm.param)
            if triggers then
              if arg.paramid == 1038 then
                if #triggers == 1 then
                  table.insert(self.m_blockUseEvent, {
                    triggerid = triggers[1],
                    curid = arg.id,
                    spaceid = arg.workspace:GetId(),
                    isgroup = false
                  })
                else
                  print("count fail1  #triggers ", #triggers)
                end
              elseif arg.paramid == 1039 then
                if 1 <= #triggers then
                  table.insert(self.m_blockUseEvent, {
                    triggerid = triggers[1],
                    curid = arg.id,
                    spaceid = arg.workspace:GetId(),
                    isgroup = true
                  })
                else
                  print("count fail2   #triggers ", #triggers)
                end
              end
            end
          elseif sm.factor == ScriptSupportTrigger.scriptFactorID then
            local title = sm.param and sm.param[2] or ""
            local content = sm.param and sm.param[1] or ""
            local value = GetInst("VisualCodeDataManager"):GenValueByTitleContent(title, content)
            workspace:SetBlockValue(arg.id, value, nil, VisualCodeDef.ParamType.Input)
          elseif sm.factor == ScriptSupportTrigger.devgoodsFactorID then
            local itemid = sm.param and sm.param[1] or 0
            if arg.innerBlock then
              local inerid = arg.innerBlock.id
              workspace:BlockUnPlugRow(inerid)
              workspace:DeleteBlockById(inerid)
            end
            workspace:SetBlockValue(arg.id, itemid, nil, 2)
          elseif sm.factor == 1 or sm.factor == 2 then
            local value = self:_TransfromInput(sm)
            if arg.innerBlock then
              local inerid = arg.innerBlock.id
              workspace:BlockUnPlugRow(inerid)
              workspace:DeleteBlockById(inerid)
            end
            workspace:SetBlockValue(arg.id, value, nil, 1)
          else
            local factorid = sm.factor
            local tmBlock
            if factorid == 100005 then
              tmBlock = self:_GetInnerBlockByType(sm.param[1], workspace, arg.id)
              sm = sm.param[1]
            else
              if factorid and SpcFunctionTransfromID[factorid] then
                factorid = SpcFunctionTransfromID[factorid]
              end
              tmBlock = self:Transition2Block(factorid)
            end
            if tmBlock then
              workspace:BlockPlugRow(tmBlock.id, arg.id)
              if tmBlock.messages[1].args then
                self:TransitionBlockParam(workspace, tmBlock.messages[1].args, sm.param, sm.factor)
              end
            else
              print("convert fail _TransfromObject ", factorid)
            end
          end
        end
      elseif typesm == "number" or typesm == "string" then
        local value = self:_TransfromInput(sm)
        if arg.innerBlock then
          local inerid = arg.innerBlock.id
          workspace:BlockUnPlugRow(inerid)
          workspace:DeleteBlockById(inerid)
        end
        workspace:SetBlockValue(arg.id, value, nil, 1)
      end
    end
    if finish then
      break
    end
  end
  return true
end

function Triggers2BlocksMgr:_TransfromInput(param)
  local typename = type(param)
  if typename == "table" then
    if param.factor == 1 or param.factor == 2 then
      return param.param
    end
  elseif typename == "number" or typename == "string" or typename == "boolean" then
    return param
  end
  print("error _TransfromInput ", param)
end

function Triggers2BlocksMgr:_TransfromEnum(param)
  if param.factor == ScriptSupportTrigger.enumFactorID and type(param.param) ~= "table" then
    return param.param
  end
  print("error _TransfromEnum ConvertParam ", param)
end

function Triggers2BlocksMgr:_TransfromResource(param)
  if param.factor == ScriptSupportTrigger.resourceFactorID then
    local value = param.param
    if type(value) ~= "table" then
      return value
    elseif value.factor then
      if value.factor == 17 then
        return value.param
      else
        return value.param
      end
    end
  end
  print("error _TransfromResource ", param)
end

function Triggers2BlocksMgr:_TransfromObject(param)
  if param.factor == ScriptSupportTrigger.objFactorID then
    local value = param.param
    if type(value) ~= "table" then
      return value
    end
  end
  print("error _TransfromObject ", param)
end

function Triggers2BlocksMgr:_GetInnerBlockByType(sm, workspace, parentid)
  if sm.factor == ScriptSupportTrigger.enumFactorID then
    local enumid = sm.param
    if SpcEnumTransfromID[enumid] then
      enumid = SpcEnumTransfromID[enumid]
      return self:Transition2Block(enumid)
    end
  elseif sm.factor == ScriptSupportTrigger.varFactorID then
    local scope = math.modf(sm.param / 100000000)
    local temp1 = math.fmod(sm.param, 100000000)
    local vtype = math.modf(temp1 / 10000)
    local blockCfg = GetInst("VisualCodeCreater"):GetCustomVarBlockCfg(sm.param, VarDatacfg[vtype].checktype, scope == 2)
    if blockCfg then
      return self:_MakeBlock(blockCfg)
    end
  elseif sm.factor == ScriptSupportTrigger.objFactorID then
    local value = self:_TransfromObject(sm)
    if value then
      workspace:SetBlockValue(parentid, value, nil, 7)
    end
  else
    local factorid = sm.factor
    if factorid and SpcFunctionTransfromID[factorid] then
      factorid = SpcFunctionTransfromID[factorid]
    end
    local tmBlock = self:Transition2Block(factorid)
    if tmBlock then
      return tmBlock
    else
      return self:Transition2Block(10005)
    end
  end
end

function Triggers2BlocksMgr:_Append2EnumSwitch(sm1, sm2)
  local sm = {
    factor = 999999,
    paramtype = 1013,
    param = 100001
  }
  if sm1.param == 90001 and sm2.param == 320001 or sm1.param == 90002 and sm2.param == 320002 then
    sm.param = 100001
  else
    sm.param = 100002
  end
  return sm
end

function Triggers2BlocksMgr:WalkString(content, paramid, dtype)
  local walktype = {
    [1] = {dtype = "string", defvalue = ""},
    [2] = {dtype = "number", defvalue = 0},
    [3] = {dtype = "string", defvalue = ""}
  }
  local walkstrs = {}
  local curstr = ""
  local maxlen = 65520
  local curlen = 0
  
  local function walkBlock(block)
    local nextBlock = block.nextBlock
    if nextBlock then
      walkBlock(nextBlock)
    end
    local messages = block.messages
    if messages then
      for _, message in ipairs(messages) do
        local args = message.args
        if args then
          for _, arg in ipairs(args) do
            if arg.paramid == paramid and type(arg.value) == walktype[dtype].dtype and arg.value ~= walktype[dtype].defvalue then
              if dtype == 1 then
                if curlen + string.len(arg.value) < maxlen then
                  curlen = curlen + string.len(arg.value) + 3
                  curstr = curstr .. "[" .. arg.value .. "],"
                else
                  table.insert(walkstrs, curstr)
                  curlen = 0
                  curstr = ""
                end
              elseif paramid == 1046 then
                table.insert(walkstrs, {
                  audioid = math.abs(arg.value)
                })
              else
                table.insert(walkstrs, arg.value)
              end
            elseif arg.innerBlock then
              walkBlock(arg.innerBlock)
            elseif arg.nextBlock then
              walkBlock(arg.nextBlock)
            end
          end
        end
      end
    end
  end
  
  local function parsetrigger(block, pos)
    if not block then
      return
    end
    for _, action in ipairs(block) do
      local block = action.block
      if block and block.messages then
        for _, message in ipairs(block.messages) do
          local args = message.args
          if args then
            for _, arg in ipairs(args) do
              if arg.paramid == paramid and type(arg.value) == walktype[dtype].dtype and arg.value ~= walktype[dtype].defvalue then
                if dtype == 1 then
                  if curlen + string.len(arg.value) < maxlen then
                    curlen = curlen + string.len(arg.value) + 3
                    curstr = curstr .. "[" .. arg.value .. "],"
                  else
                    table.insert(walkstrs, curstr)
                    curlen = 0
                    curstr = ""
                  end
                elseif paramid == 1046 then
                  table.insert(walkstrs, {
                    audioid = math.abs(arg.value)
                  })
                else
                  table.insert(walkstrs, arg.value)
                end
              elseif arg.innerBlock then
                walkBlock(arg.innerBlock)
              elseif arg.nextBlock then
                walkBlock(arg.nextBlock)
              end
            end
          end
        end
      end
    end
  end
  
  local topBlockDB = content.topBlockDB
  if topBlockDB then
    for k = 1, #topBlockDB do
      local blockDb = topBlockDB[k]
      if blockDb.type == "trigger_block" then
        if blockDb.children.action then
          parsetrigger(blockDb.children.action)
        end
        if blockDb.children.condition then
          parsetrigger(blockDb.children.condition)
        end
        if blockDb.children.event then
          parsetrigger(blockDb.children.event)
        end
      elseif blockDb.type == "EVENT" then
        walkBlock(blockDb)
      elseif blockDb.type == "function_def" then
        if blockDb.nextBlock then
          walkBlock(blockDb.nextBlock)
        end
      else
        walkBlock(blockDb)
      end
    end
  end
  if curstr ~= "" then
    table.insert(walkstrs, curstr)
  end
  return walkstrs
end

function Triggers2BlocksMgr:TransProject(content)
  if not content.topBlockDB then
    return {}
  end
  local group = {}
  for i = 1, #content.topBlockDB do
    local data = content.topBlockDB[i]
    local triggers
    local add = false
    if data.type == "EVENT" and data.ID then
      triggers = {
        event = {},
        title = data.extraParam and data.extraParam["1"] or "",
        triggerid = data.id
      }
      self:TransTriggerBlock(triggers, data)
      add = next(triggers.event) ~= nil
    elseif data.children then
      triggers = {
        event = {},
        title = data.extraParam and data.extraParam["1"] or "",
        triggerid = data.id
      }
      local event = data.children.event
      for j = 1, #event do
        add = true
        self:TransTriggerBlock(triggers, event[j].block)
      end
      local condition = data.children.condition
      for j = 1, #condition do
        self:TransTriggerBlock(triggers, condition[j].block, "")
      end
      local action = data.children.action
      for j = 1, #action do
        add = true
        self:TransTriggerBlock(triggers, action[j].block)
      end
    elseif data.type == "function_def" then
      triggers = {
        event = {},
        title = "func",
        triggerid = data.id
      }
      self:TransTriggerBlock(triggers, data)
      add = next(triggers.event) ~= nil
    end
    if add then
      table.insert(group, triggers)
      if not group.name then
        group.name = content.name or "new"
        group.id = content.id
      end
      group.actorid = content.actorid
    end
  end
  return group
end

function Triggers2BlocksMgr:parseMessages(data, trigger, iscondition, event)
  local param = {}
  for i = 1, #data do
    if i == 1 and data[i].msg then
      param.desc = data[i].msg
    end
    local args = data[i].args
    if args then
      for j = 1, #args do
        local arg = args[j]
        if not iscondition or iscondition and i == 1 then
          local str = ""
          local block = arg.innerBlock
          if arg.paramid and arg.paramid == 1057 then
            local tmcfg = GetInst("CsvConfig"):GetOneLineById("CodeBlockParam", arg.paramid)
            if tmcfg then
              str = tmcfg.Name .. "<p" .. j .. ">"
            end
          elseif block then
            if iscondition then
              param.paramid = block.ID
            end
            if block.type == "var_valueLib" then
              str = "<p" .. j .. ">"
              local value = block.value
              if value then
                local tmcfg = GetInst("VisualCodeSelectorVarlibData"):GetVarlibDef(value)
                if tmcfg then
                  str = tmcfg.name .. "<p" .. j .. ">"
                end
              elseif block.messages[1].args then
                local tmstr = block.messages[1].msg
                for a = 1, #block.messages[1].args do
                  local aa = block.messages[1].args[a]
                  if a == 1 then
                    local tmcfg = GetInst("CsvConfig"):GetOneLineById("CodeBlockParam", aa.paramid)
                    if tmcfg then
                      tmstr = string.gsub(tmstr, "%%" .. a, tmcfg.Name, 1)
                    end
                  else
                    local value = aa.innerBlock.value
                    if value then
                      local tmcfg = GetInst("VisualCodeSelectorVarlibData"):GetVarlibDef(value)
                      if tmcfg then
                        tmstr = string.gsub(tmstr, "%%" .. a, tmcfg.name, 1)
                      else
                        tmstr = string.gsub(tmstr, "%%" .. a, "", 1)
                      end
                    end
                  end
                end
                str = tmstr .. "<p" .. j .. ">"
              else
                str = "<p" .. j .. ">"
              end
            elseif block.messages[1].args then
              local tmstr = block.messages[1].msg
              for a = 1, #block.messages[1].args do
                local aa = block.messages[1].args[a]
                param[a] = aa.paramid
                if not iscondition then
                  local tmcfg = GetInst("CsvConfig"):GetOneLineById("CodeBlockParam", aa.paramid)
                  if tmcfg then
                    tmstr = string.gsub(tmstr, "%%" .. a, tmcfg.Name, 1)
                  end
                  str = tmstr .. "<p" .. j .. ">"
                else
                  if not aa.innerBlock then
                    tmstr = string.gsub(tmstr, "%%" .. a, "<p" .. a .. ">", 1)
                  else
                    local iner = aa.innerBlock
                    if iner.type == "var_valueLib" then
                      local value = iner.value
                      if value then
                        local tmcfg = GetInst("VisualCodeSelectorVarlibData"):GetVarlibDef(value)
                        if tmcfg then
                          tmstr = string.gsub(tmstr, "%%" .. a, tmcfg.name .. "<p" .. a .. ">", 1)
                        else
                          tmstr = string.gsub(tmstr, "%%" .. a, "<p" .. a .. ">", 1)
                        end
                      elseif iner.messages[1].args then
                        local ssstr = iner.messages[1].msg
                        if iner.messages[1].args then
                          for s = 1, #iner.messages[1].args do
                            local aa = iner.messages[1].args[s]
                            if s == 1 then
                              local tmcfg = GetInst("CsvConfig"):GetOneLineById("CodeBlockParam", aa.paramid)
                              if tmcfg then
                                ssstr = string.gsub(ssstr, "%%" .. s, tmcfg.Name, 1)
                              end
                            else
                              local value = aa.innerBlock.value
                              if value then
                                local tmcfg = GetInst("VisualCodeSelectorVarlibData"):GetVarlibDef(value)
                                if tmcfg then
                                  ssstr = string.gsub(ssstr, "%%" .. s, tmcfg.name, 1)
                                else
                                  ssstr = string.gsub(ssstr, "%%" .. s, "", 1)
                                end
                              end
                            end
                          end
                        end
                        tmstr = string.gsub(tmstr, "%%" .. a, ssstr .. "<p" .. a .. ">", 1)
                      else
                        tmstr = string.gsub(tmstr, "%%" .. a, "<p" .. a .. ">", 1)
                      end
                    else
                      local smstr = iner.messages[1].msg
                      if iner.messages[1].args then
                        for s = 1, #iner.messages[1].args do
                          local tmcfg = GetInst("CsvConfig"):GetOneLineById("CodeBlockParam", iner.messages[1].args[s].paramid)
                          if tmcfg then
                            smstr = string.gsub(smstr, "%%" .. s, tmcfg.Name, 1)
                          end
                        end
                      end
                      tmstr = string.gsub(tmstr, "%%" .. a, smstr .. "<p" .. a .. ">", 1)
                    end
                  end
                  str = tmstr
                end
              end
            else
              str = "<p" .. j .. ">"
            end
          else
            str = "<p" .. j .. ">"
          end
          if not iscondition then
            param[j] = arg.paramid
          end
          param.desc = string.gsub(param.desc, "%%" .. j, str, 1)
        end
        if arg.nextBlock then
          self:TransTriggerBlock(trigger, arg.nextBlock)
        end
        if iscondition and arg.innerBlock and i ~= 1 then
          local tmsg = data[i].msg or ""
          self:TransTriggerBlock(trigger, arg.innerBlock, tmsg)
        end
      end
    end
  end
  return param
end

local conditiontype = {
  repeat_forever = true,
  control_repeat = true,
  repeat_until = true,
  repeat_exit = true,
  control_ifelse = true,
  wait_until = true
}

function Triggers2BlocksMgr:TransTriggerBlock(trigger, data, feature)
  if data.ID or data.type == "function_call" then
    if data.type == "EVENT" then
      local param = self:parseMessages(data.messages, trigger)
      if not param.paramid then
        param.paramid = data.ID
      end
      if #param == 1 then
        if data.messages[1].args[1] then
          local value
          if data.messages[1].args[1].enumid then
            local enumcfg = GetInst("CsvConfig"):GetOneLineById("CodeBlockEnum", data.messages[1].args[1].enumid)
            if enumcfg then
              value = enumcfg.Name
            end
          else
            value = data.messages[1].args[1].value
          end
          if value then
            param.desc = string.gsub(param.desc, "<p1>", tostring(value), 1)
          end
        end
      elseif 1 < #param then
        local num = #param
        if num > #data.messages[1].args then
          num = #data.messages[1].args
        end
        for i = 1, num do
          local value
          if data.messages[1].args[i].enumid then
            local enumcfg = GetInst("CsvConfig"):GetOneLineById("CodeBlockEnum", data.messages[1].args[i].enumid)
            if enumcfg then
              value = enumcfg.Name
            end
          else
            value = data.messages[1].args[i].value
          end
          if value then
            param.desc = string.gsub(param.desc, "%%" .. i, tostring(value), 1)
          end
        end
      end
      table.insert(trigger.event, param)
    end
  elseif data.type == "function_def" then
    local param = {}
    param.paramid = data.id
    param.desc = data.messages[1].msg
    local args = data.messages[1].args
    for i = 1, #args do
      local str = args[i].value
      if i ~= 1 then
        str = str .. "%%" .. i - 1
        param[i - 1] = args[i].paramid
      else
        trigger.title = str
      end
      param.desc = string.gsub(param.desc, "%%" .. i, str, 1)
    end
    table.insert(trigger.event, param)
  end
  if data.nextBlock then
    self:TransTriggerBlock(trigger, data.nextBlock)
  end
end
