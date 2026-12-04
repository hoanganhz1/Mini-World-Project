local MsgCodeMgr = Class("MsgCodeMgr")
local instance
local DEFAULTMSG = 55565
SystemEnum = {
  TaskService = "TaskService",
  ConvertService = "ConvertService",
  ConvertTokenService = "ConvertTokenService",
  MisraDiscountMallService = "MisraDiscountMallService",
  MailService = "MailService"
}

function MsgCodeMgr:GetInst()
  if not _G.MsgCodeMgr or not instance then
    instance = ClassList.MsgCodeMgr.instance()
    _G.MsgCodeMgr = instance
    instance:Init()
  end
  return _G.MsgCodeMgr
end

function MsgCodeMgr:Init()
  self.code_data = {}
end

function MsgCodeMgr:RegistMsgCode(systemEnum, defaultMsgId, msgCodeConf)
  if systemEnum then
    self.code_data[systemEnum] = {}
    self.code_data[systemEnum].conf = msgCodeConf or {}
    self.code_data[systemEnum].def_msg_id = defaultMsgId or DEFAULTMSG
    return self.code_data[systemEnum]
  end
end

function MsgCodeMgr:UnRegistMsgCode(systemEnum)
  if systemEnum then
    self.code_data[systemEnum] = nil
  end
end

function MsgCodeMgr:GetMsgId(systemEnum, code)
  if systemEnum and code then
    local codedata = self.code_data[systemEnum]
    if codedata then
      local msg = codedata.conf[tonumber(code)]
      if msg then
        return msg.msgId or DEFAULTMSG
      else
        return codedata.def_msg_id
      end
    end
  end
  return DEFAULTMSG
end

function RegistMsgCode(systemEnum, defaultMsgId, msgCodeConf)
  local inst = GetInst("MsgCodeMgr")
  if inst then
    inst:RegistMsgCode(systemEnum, defaultMsgId, msgCodeConf)
  end
end

function UnRegistMsgCode(systemEnum)
  local inst = GetInst("MsgCodeMgr")
  if inst then
    inst:UnRegistMsgCode(systemEnum)
  end
end

function GetMsgId(systemEnum, code)
  local inst = GetInst("MsgCodeMgr")
  if inst then
    return inst:GetMsgId(systemEnum, code)
  end
end

function GetMsgStr(systemEnum, code, param, ...)
  local inst = GetInst("MsgCodeMgr")
  if inst then
    local msgId = inst:GetMsgId(systemEnum, code)
    local str = GetS(msgId, ...)
    if param then
      if param.addCode then
        str = str .. tostring(code or 0)
      end
      if param.msg then
        str = str .. " " .. param.msg
      end
    end
    return str
  end
end

function ShowMsgCodeTips(systemEnum, code, param, ...)
  local inst = GetInst("MsgCodeMgr")
  if inst then
    local str = GetMsgStr(systemEnum, code, param, ...)
    ShowGameTips(str)
  end
end

MsgCodeMgr:GetInst()
