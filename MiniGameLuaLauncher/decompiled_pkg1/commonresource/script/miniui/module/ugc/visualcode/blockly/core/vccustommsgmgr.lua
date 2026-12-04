local VCCustomMsgMgr = ClassEx("VCCustomMsgMgr")
local instance

function VCCustomMsgMgr:GetInst()
  if instance == nil then
    instance = ClassList.VCCustomMsgMgr.instance()
  end
  return instance
end

function VCCustomMsgMgr:Init(param)
  self.owid = 0
  self.uin = 0
  self.createTime = 0
  self.bValid = false
  self.messageDB = {}
  self.messageReferMap = {}
  self.bDirty = false
  self.modpkgid = ""
end

function VCCustomMsgMgr:EnterWorld(owid, uin)
  self.owid = owid
  self.uin = uin
  self.messageDB = {}
  self.messageReferMap = {}
  self.bDirty = false
  self.modpkgid = ""
  if self:Load() then
    self.bValid = true
    return true
  end
  self.owid = 0
  self.uin = 0
  return false
end

function VCCustomMsgMgr:LeaveWorld()
  self:Save()
  self.owid = 0
  self.uin = 0
  self.messageDB = nil
  self.messageReferMap = nil
  self.bValid = false
  self.bDirty = false
  self.modpkgid = ""
end

function VCCustomMsgMgr:Load()
  local file = self:GetMsgFileName()
  if not GetInst("UgcFileSystem"):IsFileExisted(file) then
    self.createTime = os.time()
    self.bValid = true
    self.bDirty = true
    self:Save()
    return true
  end
  local json = GetInst("VCBlockMgr"):ReadFile(file)
  local cfg = GetInst("UgcFileSystem"):Json2Table(json)
  local fromid = UGCGetInst("UGCMgr"):GetCurOwid()
  local ingcheck = false
  if UGCLuaMgr then
    ingcheck = UGCLuaMgr:IsInternalUgcTest()
  end
  if self.modpkgid ~= "" then
    local gamemod = ModMgr:getMapModByUUID(self.modpkgid)
    if gamemod then
      ingcheck = true
    end
  end
  if not (cfg and "table" == type(cfg) and cfg.owid) or cfg.owid ~= self.owid and cfg.owid ~= fromid or (not cfg.uin or cfg.uin ~= self.uin) and not ingcheck then
    print("VCCustomMsgMgr:Load Warning: Invalid!!!")
    local tempfile = file .. "." .. os.time()
    GetInst("VCBlockMgr"):SaveFile(tempfile, json)
    self.createTime = os.time()
    self.bValid = true
    self.bDirty = true
    self:Save()
    return true
  end
  self:InitFromTable(cfg)
  self.bValid = true
  return true
end

function VCCustomMsgMgr:Save()
  if self.bValid and self.bDirty then
    local file = self:GetMsgFileName()
    local json = GetInst("UgcFileSystem"):Table2Json(self:ToTable())
    GetInst("VCBlockMgr"):SaveFile(file, json)
    self.bDirty = false
  end
end

function VCCustomMsgMgr:GetRootDir()
  if self.modpkgid ~= "" then
    return "data/w" .. self.owid .. "/modpkg/user_1_" .. self.modpkgid .. "/visualcode/"
  end
  local dir = "data/w" .. self.owid .. "/visualcode/"
  return dir
end

function VCCustomMsgMgr:GetMsgFileName()
  return self:GetRootDir() .. "custommsg.db"
end

function VCCustomMsgMgr:InitFromTable(cfg)
  self:CopyMember(cfg, self)
end

function VCCustomMsgMgr:ToTable()
  local cfg = {}
  self:CopyMember(self, cfg)
  return cfg
end

function VCCustomMsgMgr:CopyMember(src, desc)
  desc.owid = src.owid
  desc.uin = src.uin
  desc.createTime = src.createTime
  if src.messageDB then
    desc.messageDB = UgcDeepCopy(src.messageDB)
  end
  if src.messageReferMap then
    desc.messageReferMap = UgcDeepCopy(src.messageReferMap)
  end
end

function VCCustomMsgMgr:GenUUID()
  local uuid = "m"
  uuid = uuid .. os.time()
  uuid = uuid .. math.random(10000, 99999)
  return uuid
end

function VCCustomMsgMgr:GetMsgById(id)
  if not id then
    return nil
  end
  if self.messageDB then
    for i = 1, #self.messageDB do
      if self.messageDB[i].id == id then
        return self.messageDB[i]
      end
    end
  end
  return nil
end

function VCCustomMsgMgr:GetWorkspaceMsgReferList(workspaceId, msgid)
  if not self.messageReferMap[workspaceId] then
    return nil
  end
  local List = {}
  for blockid, argList in pairs(self.messageReferMap[workspaceId]) do
    if blockid and argList then
      local item = {}
      item.blockid = blockid
      item.args = {}
      for argid, arginfo in pairs(argList) do
        if argid and arginfo and arginfo.value and arginfo.value == msgid then
          table.insert(item.args, argid)
        end
      end
      if #item.args > 0 then
        table.insert(List, item)
      end
    end
  end
  return List
end

function VCCustomMsgMgr:IsMsgReferBlock(workspaceId, blockid)
  if not self.messageReferMap[workspaceId] then
    return false
  end
  if not self.messageReferMap[workspaceId][blockid] then
    return false
  end
  return true
end

function VCCustomMsgMgr:OnMsgDeleted(id)
end

function VCCustomMsgMgr:OnArgSetValue(workspaceId, blockid, argid, value)
  if not self.messageReferMap[workspaceId] then
    self.messageReferMap[workspaceId] = {}
  end
  if not self.messageReferMap[workspaceId][blockid] then
    self.messageReferMap[workspaceId][blockid] = {}
  end
  if not self.messageReferMap[workspaceId][blockid][argid] then
    self.messageReferMap[workspaceId][blockid][argid] = {}
  end
  self.messageReferMap[workspaceId][blockid][argid].value = value
  self.bDirty = true
  self:Save()
end

function VCCustomMsgMgr:ClearMsgArgBlockValue(workspaceId, blockid, argid)
  if not self.messageReferMap[workspaceId] then
    return false
  end
  if not self.messageReferMap[workspaceId][blockid] then
    return false
  end
  if not self.messageReferMap[workspaceId][blockid][argid] then
    return false
  end
  self.messageReferMap[workspaceId][blockid][argid].value = nil
  self.bDirty = true
end

function VCCustomMsgMgr:OnDeleteMsgReferBlock(workspaceId, blockid)
  if not self.messageReferMap[workspaceId] then
    return false
  end
  if not self.messageReferMap[workspaceId][blockid] then
    return false
  end
  self.messageReferMap[workspaceId][blockid] = nil
  self.bDirty = true
  return true
end

function VCCustomMsgMgr:OnDeleteWorkspace(workspaceId)
  if not self.messageReferMap[workspaceId] then
    return false
  end
  self.messageReferMap[workspaceId] = nil
  self.bDirty = true
  return true
end

function VCCustomMsgMgr:ConstructCustomEventArgName(argblockId)
  local paramname = "arg_" .. (argblockId or "")
  return paramname
end

function VCCustomMsgMgr:IsMsgNameValid(name)
  for i = 1, #self.messageDB do
    if self.messageDB[i].name == name then
      return false
    end
  end
  return true
end

function VCCustomMsgMgr:CreateMsgName(str)
  local name
  str = str or GetS(300196)
  for i = #self.messageDB + 1, 100000 do
    name = str .. i
    if self:IsMsgNameValid(name) then
      return name
    end
  end
end

function VCCustomMsgMgr:CreateMsg(name, argList, msgid)
  local msg = {}
  if msgid then
    msg = self:GetMsgById(msgid)
    if msg == nil then
      return nil
    end
  end
  if not self:IsMsgNameValid(name) and msgid == nil then
    return nil
  end
  if argList then
    for i = 1, #argList do
      argList[i].id = argList[i].id or self:GenUUID()
    end
  end
  msg.name = name
  msg.argList = argList
  if not msgid then
    msg.id = self:GenUUID()
    table.insert(self.messageDB, msg)
  end
  self.bDirty = true
  self:Save()
  return msg
end

function VCCustomMsgMgr:DeleteMsg(id)
  for i = 1, #self.messageDB do
    if self.messageDB[i].id == id then
      table.remove(self.messageDB, i)
      self:OnMsgDeleted(id)
      self.bDirty = true
      self:Save()
      return true
    end
  end
  return false
end

function VCCustomMsgMgr:ModifyMsgName(id, name)
  if not self:IsMsgNameValid(name) then
    return false
  end
  local msg = self:GetMsgById(id)
  if not msg then
    return false
  end
  msg.name = name
  self.bDirty = true
  self:Save()
  return true
end

function VCCustomMsgMgr:GetMsgList()
  return self.messageDB
end

function VCCustomMsgMgr:GetMsgArgList(msgid)
  local msg = self:GetMsgById(msgid)
  if not msg then
    return nil
  end
  return msg.argList
end

function VCCustomMsgMgr:ConstrucMSG(argCount)
  local msg = ""
  for i = 1, argCount do
    msg = msg .. "%" .. i
  end
  return msg
end

function VCCustomMsgMgr:ConstructMsgEvent(msgid)
  local msg = self:GetMsgById(msgid)
  if not msg then
    return nil
  end
  local argList = msg.argList
  local blockcfg = {
    type = VCSpecialType.MSGEVENT,
    name = VCBlockName.Event,
    preStatement = VSStatementType.Null,
    blockType = VSBlockType.Event,
    Type = VisualCodeDef.ShowBlockType.EVENT,
    messages = {
      {
        msg = "",
        args = {}
      }
    }
  }
  blockcfg.messages[1].msg = self:ConstrucMSG(#argList + 1)
  blockcfg.messages[1].args[1] = self:FirstArgTemp()
  for i = 1, #argList do
    local arg = self:MsgEventArgTemp(argList[i])
    table.insert(blockcfg.messages[1].args, arg)
  end
  return blockcfg
end

function VCCustomMsgMgr:ConstructMsgAction(msgid)
  local msg = self:GetMsgById(msgid)
  if not msg then
    return nil
  end
  local argList = msg.argList
  local blockcfg = {
    type = VCSpecialType.MSGACTION,
    name = VCBlockName.Action,
    blockType = VSBlockType.Action,
    Type = VisualCodeDef.ShowBlockType.ACTION,
    messages = {
      {
        msg = "",
        args = {}
      }
    }
  }
  blockcfg.messages[1].msg = self:ConstrucMSG(#argList + 1)
  blockcfg.messages[1].args[1] = self:FirstArgTemp()
  for i = 1, #argList do
    local arg = self:MsgActionArgTemp(argList[i])
    table.insert(blockcfg.messages[1].args, arg)
  end
  return blockcfg
end

function VCCustomMsgMgr:FirstArgTemp()
  local arg = {
    type = VCInputType.InputDropDown,
    name = VCBlockName.CustomMsgArg,
    paramid = 1090,
    check = VisualCodeDef.blockUIDef.BROADCAST_TYPE,
    leftorright = 1
  }
  return arg
end

function VCCustomMsgMgr:MsgEventArgTemp(UIArg)
  local arg = {}
  arg.type = UIArg.type
  arg.checktype = UIArg.checktype
  arg.name = VCBlockName.CustomMsgArg
  arg.value = UIArg.value
  arg.referId = UIArg.id
  if UIArg.checktype == VCValueType.Number then
    arg.output = 6
    arg.paramid = 1005
    arg.valuetype = 1
    arg.leftorright = 1
  elseif UIArg.checktype == VCValueType.String then
    arg.output = 11
    arg.paramid = 1010
    arg.valuetype = 1
    arg.leftorright = 1
  end
  return arg
end

function VCCustomMsgMgr:MsgActionArgTemp(UIArg)
  local arg = {}
  arg.type = VCInputType.InputValue
  arg.checktype = UIArg.checktype
  arg.name = VCBlockName.CustomMsgArg
  arg.referId = UIArg.id
  if UIArg.checktype == VCValueType.Number then
    arg.check = 6
    arg.paramid = 1005
    arg.valuetype = 1
    arg.leftorright = 1
    arg.value = 0
  elseif UIArg.checktype == VCValueType.String then
    arg.check = 11
    arg.paramid = 1010
    arg.valuetype = 1
    arg.leftorright = 1
    arg.value = GetS(300198)
  end
  return arg
end

function VCCustomMsgMgr:MsgEventArgToBlockCfg(eventArg)
end

function VCCustomMsgMgr:SwitchCustomMsgLib(uuid)
  if uuid ~= "" and (uuid == ModMgr:getMapDefaultModUUID() or not ModMgr:getMapModByUUID(uuid)) then
    uuid = ""
  end
  if self.modpkgid ~= uuid then
    self:Save()
    self.messageDB = {}
    self.messageReferMap = {}
    self.modpkgid = uuid
    if self:Load() then
      self.bValid = true
      self.bDirty = true
    else
      self.modpkgid = ""
    end
    self.messageDB = self.messageDB or {}
    self.messageReferMap = self.messageReferMap or {}
  end
end

function VCCustomMsgMgr:MsgAIActionArgTemp(index, msginfo, bevent)
  local UIArg = msginfo.argList[index]
  local arg = {}
  arg.type = bevent and UIArg.type or VCInputType.InputValue
  arg.checktype = UIArg.checktype
  arg.name = VCBlockName.CustomMsgArg
  arg.referId = "msg_" .. msginfo.id .. "_" .. UIArg.id
  arg.value = msginfo.name .. "_" .. UIArg.value
  if UIArg.checktype == VCValueType.Number then
    arg.check = 6
    arg.paramid = 1005
    arg.valuetype = 1
    arg.leftorright = 1
  elseif UIArg.checktype == VCValueType.String then
    arg.check = 11
    arg.paramid = 1010
    arg.valuetype = 1
    arg.leftorright = 1
  end
  return arg
end
