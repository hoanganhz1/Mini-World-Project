local MembersSysService = Class("MembersSysService")
local instance

function MembersSysService:GetInst()
  if instance == nil then
    instance = ClassList.MembersSysService.instance()
  end
  return instance
end

function MembersSysService:MemberSysEnable()
  return ns_business_config.vip_open_status
end

function MembersSysService:ReqMembersSysInfo(call)
  if not self:MemberSysEnable() then
    return
  end
  local url = g_http_root .. "/miniw/business?"
  local reqParams = {
    act = "vip_get_data"
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  ns_http.func.rpc(url, call, nil, nil, true, true)
end

function MembersSysService:ReqPayForMembers(type, call)
  if not self:MemberSysEnable() then
    return
  end
  local url = g_http_root .. "/miniw/business?"
  local reqParams = {
    act = "vip_mini_goto_buy",
    buy_id = type or 1
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  ShowLoadLoopFrame(true, "MembersSysService:reqPayForMembers business?act=vip_mini_goto_buy")
  ns_http.func.rpc(url, function(ret)
    ShowLoadLoopFrame(false)
    if call then
      call(ret)
    end
  end, nil, nil, true, true)
end

function MembersSysService:ReqDeveloperstorePayForMembers(viptype, param, call)
  if not self:MemberSysEnable() then
    return
  end
  local url = g_http_root .. "/miniw/business?"
  local reqParams = param
  reqParams.act = "vip_mini_goto_buy"
  reqParams.buy_id = viptype or 1
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  ShowLoadLoopFrame(true, "MembersSysService:ReqDeveloperstorePayForMembers business?act=vip_mini_goto_buy")
  ns_http.func.rpc(url, function(ret)
    ShowLoadLoopFrame(false)
    if call then
      call(ret)
    end
  end, nil, nil, true, true)
end

function MembersSysService:ReqUseMembersExperienceCard(itemid, num, call)
  if not self:MemberSysEnable() then
    return
  end
  local url = g_http_root .. "/miniw/business?"
  local reqParams = {
    act = "vip_mini_use_item",
    itemid = itemid,
    itemnum = num
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  ShowLoadLoopFrame(true, "MembersSysService:reqUseMembersExperienceCard business?act=vip_mini_use_item")
  ns_http.func.rpc(url, function(ret)
    ShowLoadLoopFrame(false)
    if call then
      call(ret)
    end
    self:DealWithErrorCode(ret)
  end, nil, nil, true, true)
end

function MembersSysService:ReqGroupMembersInfo(tUin, call)
  if not self:MemberSysEnable() then
    return
  end
  local paramUins = table.concat(tUin, "_")
  local url = g_http_root .. "/miniw/business?"
  local reqParams = {
    act = "vip_get_uinlst_vipdata",
    param_id = paramUins
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  ns_http.func.rpc(url, call, nil, nil, true, true)
end

function MembersSysService:ReqAdVoucherDetail(call)
  if not self:MemberSysEnable() then
    return
  end
  local url = g_http_root .. "/miniw/business?"
  local reqParams = {act = "ad_event"}
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  ShowLoadLoopFrame(true, "MembersSysService:ReqAdVoucherDetail business?act=ad_event")
  ns_http.func.rpc(url, function(ret)
    ShowLoadLoopFrame(false)
    if call then
      call(ret)
    end
    self:DealWithErrorCode(ret)
  end, nil, nil, true, true)
end

function MembersSysService:ReqUseAdVoucher(call)
  if not self:MemberSysEnable() then
    return
  end
  local url = g_http_root .. "/miniw/business?"
  local reqParams = {
    act = "vip_use_ad_voucher"
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  ShowLoadLoopFrame(true, "MembersSysService:ReqUseAdVoucher business?act=vip_use_ad_voucher")
  ns_http.func.rpc(url, function(ret)
    ShowLoadLoopFrame(false)
    if call then
      call(ret)
    end
    self:DealWithErrorCode(ret)
  end, nil, nil, true, true)
end

function MembersSysService:ReqSetPrivilege(vip_type, pri_type, value, call)
  if not self:MemberSysEnable() then
    return
  end
  local url = g_http_root .. "/miniw/business?"
  local reqParams = {
    act = "vip_set_privilege",
    vip_type = vip_type,
    privilege_type = pri_type,
    value = value
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  ShowLoadLoopFrame(true, "MembersSysService:ReqSetPrivilege business?act=vip_set_privilege")
  ns_http.func.rpc(url, function(ret)
    ShowLoadLoopFrame(false)
    if call then
      call(ret)
    end
    self:DealWithErrorCode(ret)
  end, nil, nil, true, true)
end

function MembersSysService:ReqCreatetVipOrder(store_id, amount, payType, call)
  if not self:MemberSysEnable() then
    return
  end
  local url = g_http_root .. "/miniw/business?"
  local serverNotify = GetServerNotify(payType)
  print("mercipayType", payType, serverNotify)
  local original_ext = GetInst("ShopMoneyPay"):GetExtendParams()
  local jsonStr = JSON:encode(original_ext)
  local ext_base64 = ns_http.func.base64_encode(jsonStr)
  local reqParams = {
    act = "create_vip_order",
    vipidx = store_id,
    cost_type = 5,
    cost_num = amount,
    server_notify = serverNotify,
    trade_id = store_id,
    ext = ext_base64
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  ShowLoadLoopFrame(true, "file:MembersSysService -- func:MembersSysService:ReqCreatetVipOrder")
  print("merci create_vip_order", url)
  ns_http.func.rpc(url, function(ret)
    ShowLoadLoopFrame(false)
    if call then
      call(ret)
    end
    self:DealWithErrorCode(ret)
  end, nil, nil, true, true)
end

function MembersSysService:ReqVipDemand(store_id, targetuin, mailtitle, mailcontent, mailctx, call)
  if not self:MemberSysEnable() then
    return
  end
  local url = g_http_root .. "/miniw/business?"
  local reqParams = {
    act = "vip_demand",
    vipidx = store_id,
    target_uin = targetuin,
    title = mailtitle,
    content = mailcontent,
    content_ctx = mailctx
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  ShowLoadLoopFrame(true, "file:MembersSysService -- func:MembersSysService:ReqVipDemand")
  ns_http.func.rpc(url, function(ret)
    ShowLoadLoopFrame(false)
    if call then
      call(ret)
    end
  end, nil, nil, true, true)
end

function MembersSysService:ReqVipGet(store_id, targetuin, mailid, call)
  if not self:MemberSysEnable() then
    return
  end
  local url = g_http_root .. "/miniw/business?"
  local reqParams = {
    act = "vip_demand_get",
    vipidx = store_id,
    target_uin = targetuin,
    mail_id = mailid
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  ShowLoadLoopFrame(true, "file:MembersSysService -- func:MembersSysService:ReqVipGet")
  ns_http.func.rpc(url, function(ret)
    ShowLoadLoopFrame(false)
    if call then
      call(ret)
    end
  end, nil, nil, true, true)
end

function MembersSysService:ReqVipDemandReply(store_id, targetuin, mailstern, mailtitle, mailcontent, reply, mailctx, mailid, call)
  if not self:MemberSysEnable() then
    return
  end
  local url = g_http_root .. "/miniw/business?"
  local reqParams = {
    act = "vip_demand_reply",
    vipidx = store_id,
    target_uin = targetuin,
    stern = mailstern,
    title = mailtitle,
    content = mailcontent,
    reply = reply,
    content_ctx = mailctx,
    mail_id = mailid
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  ShowLoadLoopFrame(true, "file:MembersSysService -- func:MembersSysService:ReqVipDemandReply")
  ns_http.func.rpc(url, function(ret)
    ShowLoadLoopFrame(false)
    if call then
      call(ret)
    end
  end, nil, nil, true, true)
end

function MembersSysService:DealWithErrorCode(ret)
  if ret and ret.ret and ret.ret ~= 0 then
    ShowGameTipsWithoutFilter(GetS(ret.ret))
  end
end
