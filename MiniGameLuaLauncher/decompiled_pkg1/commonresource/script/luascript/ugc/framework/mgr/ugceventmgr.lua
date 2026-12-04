local UGCEventMgr = UGCClass("UGCEventMgr")
local instance

function UGCEventMgr:GetInst()
  if instance == nil then
    instance = UGCClassList.UGCEventMgr.instance()
  end
  return instance
end

function UGCEventMgr:Init()
end

function UGCEventMgr:RegEvent()
end

function UGCEventMgr.UGCInstFuncCall(InstName, membFuncName, ...)
  local inst = UGCGetInst(InstName)
  local func = inst[membFuncName]
  if inst and func then
    return func(inst, ...)
  end
end

function UGCEventMgr.InstFuncCall(InstName, membFuncName, ...)
  local inst = GetInst(InstName)
  local func = inst[membFuncName]
  if inst and func then
    return func(inst, ...)
  end
end

function UGCEventMgr.AdaptEmit(tMsgHandlerInfo, tMsg, tParam)
  local emitFunc, emitObj
  for index = 1, #tMsgHandlerInfo do
    if index == 1 then
      emitObj = GetInst(tMsgHandlerInfo[index])
      if not emitObj then
        return
      end
    else
      emitFunc = emitObj[tMsgHandlerInfo[index]]
      if index ~= #tMsgHandlerInfo then
        emitObj = emitFunc
      end
    end
  end
  if not emitFunc then
    return
  end
  local msg = _G
  for index = 1, #tMsg do
    msg = msg[tMsg[index]]
  end
  if msg == _G then
    return
  end
  emitFunc(emitObj, msg, tParam)
end
