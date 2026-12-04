local ChatBubbleService = Class("ChatBubbleService")
local instance

function ChatBubbleService:GetInst()
  if instance == nil then
    instance = ClassList.ChatBubbleService.instance()
  end
  return instance
end

function ChatBubbleService:ReqChatBubblesData(call)
  local url = g_http_root .. "/miniw/business?"
  local reqParams = {
    act = "bubble_get_data"
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  ns_http.func.rpc(url, call, nil, nil, 2, true)
end

function ChatBubbleService:ReqUseBubbleItem(item_id, count, call)
  local url = g_http_root .. "/miniw/business?"
  local reqParams = {
    act = "bubble_use_item",
    item_id = item_id,
    item_num = count or 1
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  ShowLoadLoopFrame(true, "ChatBubbleService:ReqUseBubbleItem business?act=bubble_use_item")
  ns_http.func.rpc(url, function(ret)
    ShowLoadLoopFrame(false)
    if call then
      call(ret)
    end
  end, nil, nil, 2, true)
end

function ChatBubbleService:ReqSetCurrentBubbleUse(param_id, call)
  local url = g_http_root .. "/miniw/business?"
  local reqParams = {
    act = "bubble_use_record",
    param_id = param_id
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  ShowLoadLoopFrame(true, "ChatBubbleService:ReqSetCurrentBubbleUse business?act=bubble_use_record")
  ns_http.func.rpc(url, function(ret)
    ShowLoadLoopFrame(false)
    if call then
      call(ret)
    end
  end, nil, nil, 2, true)
end

function ChatBubbleService:ReqBuyBubbleItem(param_id, call)
  local url = g_http_root .. "/miniw/business?"
  local reqParams = {act = "bubble_buy", item_id = param_id}
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  ShowNoTransparentLoadLoop()
  ns_http.func.rpc(url, function(ret)
    HideNoTransparentLoadLoop()
    if call then
      call(ret)
    end
  end, nil, nil, 2, true)
end
