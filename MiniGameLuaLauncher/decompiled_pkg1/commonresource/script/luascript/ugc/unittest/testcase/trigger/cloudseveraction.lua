local CloudSeverAction = ClassEx("CloudSeverAction", ClassList.TestCaseBase)
local rankname = "rank_1"
local listname = "list_1"

function CloudSeverAction:OnStart()
  if not (GameVM and GameVM.Trigger) or not GameVM.Trigger.CloudSever then
    self:Log("CloudSeverAction GameVM is nil")
    self:SetIsSuccessEx(false)
    return
  end
  self:setOrderDataBykey()
  self:getOrderDataByKey()
  self:getOrderDataIndexValue()
  self:automaticByKey()
  self:removeOrderDataByKey()
  self:ClearOrderData()
  self:setDataListBykey()
  self:getDataListBykey()
  self:removeDataListValue()
end

function CloudSeverAction:setOrderDataBykey()
  local ret = GameVM.CloudSever:setOrderDataBykey(rankname, "ss1", 123)
  ret = GameVM.CloudSever:setOrderDataBykey(rankname, "ss1", 121)
  ret = GameVM.CloudSever:setOrderDataBykey(rankname, "ss2", 190)
  ret = GameVM.CloudSever:setOrderDataBykey(rankname, "ss3", 1)
  if ret ~= ErrorCode.OK then
    self:Log("setOrderDataBykey1 ", ret)
    self:SetIsSuccessEx(false)
  end
end

function CloudSeverAction:getOrderDataByKey()
  local function callback1(ret, k, v, ix)
    self:Log("getOrderDataByKey3 ", ret, v, k, ix)
    
    if v ~= 121 then
      self:SetIsSuccessEx(false)
    end
  end
  
  local ret = GameVM.CloudSever:getOrderDataByKey(rankname, "ss1", callback1)
  if ret ~= ErrorCode.OK then
    self:Log("getOrderDataByKey1 ", ret)
    self:SetIsSuccessEx(false)
  end
  
  local function callback2(ret, k, v, ix)
    self:Log("setOrderDataBykey2 ", ret, v, k, ix)
    if ret == true then
      self:SetIsSuccessEx(false)
    end
  end
  
  local ret = GameVM.CloudSever:getOrderDataByKey(rankname, "yyy", callback2)
  if ret ~= ErrorCode.OK then
    self:Log("getOrderDataByKey4 ", ret)
    self:SetIsSuccessEx(false)
  end
end

function CloudSeverAction:getOrderDataIndexValue()
  local function callback1(ret, k, v, ix)
    self:Log("getOrderDataIndexValue3 ", ret, v, k, ix)
    
    print(ret, v, k, ix)
  end
  
  local ret = GameVM.CloudSever:getOrderDataIndexValue(rankname, 2, callback1)
  if ret ~= ErrorCode.OK then
    self:Log("getOrderDataIndexValue1 ", ret)
    self:SetIsSuccessEx(false)
  end
  
  local function callback2(ret, k, v, ix)
    self:Log("getOrderDataIndexValue4 ", ret, v, k, ix)
    print(ret, v, k, ix)
  end
  
  local ret = GameVM.CloudSever:getOrderDataIndexValue(rankname, 100, callback2)
  if ret ~= ErrorCode.OK then
    self:Log("getOrderDataIndexValue2 ", ret)
    self:SetIsSuccessEx(false)
  end
end

function CloudSeverAction:automaticByKey()
  local ret = GameVM.CloudSever:automaticByKey(rankname, "ss3", 1, 12)
  if ret ~= ErrorCode.OK then
    self:Log("automaticByKey1 ", ret)
    self:SetIsSuccessEx(false)
  end
  
  local function callback(ret, k, v, ix)
    self:Log("automaticByKey4 ", ret, v, k, ix)
  end
  
  local ret = GameVM.CloudSever:getOrderDataByKey(rankname, "ss3", callback)
  if ret ~= ErrorCode.OK then
    self:Log("automaticByKey2 ", ret)
    self:SetIsSuccessEx(false)
  end
  local ret = GameVM.CloudSever:automaticByKey(rankname, "yyy", 1, 12)
  if ret ~= ErrorCode.OK then
    self:Log("automaticByKey3 ", ret)
    self:SetIsSuccessEx(false)
  end
  local ret = GameVM.CloudSever:getOrderDataByKey(rankname, "yyy", callback)
  if ret ~= ErrorCode.OK then
    self:Log("automaticByKey4 ", ret)
    self:SetIsSuccessEx(false)
  end
end

function CloudSeverAction:automaticByIndex()
  local ret = GameVM.CloudSever:automaticByIndex(rankname, 3, 1, 12)
  if ret ~= ErrorCode.OK then
    self:Log("automaticByIndex1 ", ret)
    self:SetIsSuccessEx(false)
  end
  
  local function callback(ret, k, v, ix)
    self:Log("automaticByIndex5 ", ret, v, k, ix)
  end
  
  local ret = GameVM.CloudSever:getOrderDataIndexValue(rankname, 3, callback)
  if ret ~= ErrorCode.OK then
    self:Log("automaticByIndex2 ", ret)
    self:SetIsSuccessEx(false)
  end
  local ret = GameVM.CloudSever:automaticByIndex(rankname, 100, 1, 12)
  if ret ~= ErrorCode.OK then
    self:Log("automaticByIndex3 ", ret)
    self:SetIsSuccessEx(false)
  end
  local ret = GameVM.CloudSever:getOrderDataIndexValue(rankname, 100, callback)
  if ret ~= ErrorCode.OK then
    self:Log("automaticByIndex4 ", ret)
    self:SetIsSuccessEx(false)
  end
end

function CloudSeverAction:removeOrderDataByKey()
  local ret = GameVM.CloudSever:removeOrderDataByKey(rankname, "ss1")
  if ret ~= ErrorCode.OK then
    self:Log("removeOrderDataByKey1 ", ret)
    self:SetIsSuccessEx(false)
  end
  
  local function callback(ret, k, v, ix)
    print(ret, v, k, ix)
  end
  
  local ret = GameVM.CloudSever:getOrderDataByKey(rankname, "ss1", callback)
  if ret ~= ErrorCode.OK then
    self:Log("removeOrderDataByKey2 ", ret)
    self:SetIsSuccessEx(false)
  end
  local ret = GameVM.CloudSever:removeOrderDataByKey(rankname, "yyy")
  if ret ~= ErrorCode.OK then
    self:Log("removeOrderDataByKey3 ", ret)
    self:SetIsSuccessEx(false)
  end
  
  local function callback2(ret, k, v, ix)
    print(ret, v, k, ix)
  end
  
  local ret = GameVM.CloudSever:getOrderDataByKey(rankname, "yyy", callback2)
  if ret ~= ErrorCode.OK then
    self:Log("removeOrderDataByKey4 ", ret)
    self:SetIsSuccessEx(false)
  end
  threadpool:wait(5)
  self:getlistCache(rankname)
end

function CloudSeverAction:ClearOrderData()
  local ret = GameVM.CloudSever:ClearOrderData(rankname)
  if ret ~= ErrorCode.OK then
    self:Log("ClearOrderData ", ret)
    self:SetIsSuccessEx(false)
  end
  
  local function callback(ret, k, v, ix)
    print(ret, v, k, ix)
  end
  
  local ret = GameVM.CloudSever:getOrderDataByKey(rankname, "ss2", callback)
  if ret ~= ErrorCode.OK then
    self:Log("ClearOrderData2 ", ret)
    self:SetIsSuccessEx(false)
  end
  threadpool:wait(3)
  self:getlistCache(rankname)
end

function CloudSeverAction:setDataListBykey()
  local ret = GameVM.CloudSever:setOrderDataBykey(listname, "ss1", 123)
  ret = GameVM.CloudSever:setOrderDataBykey(listname, "ss1.score", 121)
  ret = GameVM.CloudSever:setOrderDataBykey(listname, "ss2.789", 190)
  ret = GameVM.CloudSever:setOrderDataBykey(listname, "ss2.789", 1)
  ret = GameVM.CloudSever:setOrderDataBykey(listname, "ss2.225", 1)
  if ret ~= ErrorCode.OK then
    self:Log("setDataListBykey ", ret)
    self:SetIsSuccessEx(false)
  end
end

function CloudSeverAction:getDataListBykey()
  local function callback1(ret, k, v, ix)
    self:Log("getDataListBykey1 ", ret, v, k, ix)
  end
  
  local ret = GameVM.CloudSever:getDataListByKey(listname, "ss1", callback1)
  if ret ~= ErrorCode.OK then
    self:Log("getOrderDataByKey2 ", ret)
    self:SetIsSuccessEx(false)
  end
  
  local function callback3(ret, k, v, ix)
    self:Log("setOrderDataBykey3 ", ret, v, k, ix)
  end
  
  local ret = GameVM.CloudSever:getDataListByKey(listname, "ss1.score", callback3)
  if ret ~= ErrorCode.OK then
    self:Log("getOrderDataByKey4 ", ret)
    self:SetIsSuccessEx(false)
  end
  local ret = GameVM.CloudSever:getDataListByKey(listname, "ss1.HP", callback3)
  if ret ~= ErrorCode.OK then
    self:Log("getOrderDataByKey5 ", ret)
    self:SetIsSuccessEx(false)
  end
  
  local function callback2(ret, k, v, ix)
    self:Log("setOrderDataBykey6 ", ret, v, k, ix)
  end
  
  local ret = GameVM.CloudSever:getDataListByKey(rankname, "yyy", callback2)
  if ret ~= ErrorCode.OK then
    self:Log("getOrderDataByKey7 ", ret)
    self:SetIsSuccessEx(false)
  end
end

function CloudSeverAction:removeDataListValue()
  local ret = GameVM.CloudSever:removeDataListValue(listname, "ss1.score")
  
  local function callback1(ret, k, v, ix)
    self:Log("removeDataListValue1 ", ret, v, k, ix)
  end
  
  local ret = GameVM.CloudSever:getDataListByKey(listname, "ss1", callback1)
  if ret ~= ErrorCode.OK then
    self:Log("removeDataListValue2 ", ret)
    self:SetIsSuccessEx(false)
  end
  
  local function callback3(ret, k, v, ix)
    self:Log("removeDataListValue3 ", ret, v, k, ix)
  end
  
  local ret = GameVM.CloudSever:getDataListByKey(listname, "ss1.score", callback3)
  if ret ~= ErrorCode.OK then
    self:Log("removeDataListValue4 ", ret)
    self:SetIsSuccessEx(false)
  end
  local ret = GameVM.CloudSever:getDataListByKey(listname, "ss1.HP", callback3)
  if ret ~= ErrorCode.OK then
    self:Log("removeDataListValue5 ", ret)
    self:SetIsSuccessEx(false)
  end
  threadpool:wait(5)
  self:getlistCache(listname)
end

function CloudSeverAction:getlistCache(listname)
  local ret, caches = GameVM.CloudSever:getlistCache(listname)
  if ret == ErrorCode.OK then
    self:Log("getlistCache  = ", listname, caches)
  else
    self:SetIsSuccessEx(false)
  end
end

function CloudSeverAction:getOrderDataValueArea(listname)
  local function callback2(ret, k, v, ix)
    self:Log("getOrderDataValueArea ", ret, v, k, ix)
  end
  
  local ret, caches = GameVM.CloudSever:getOrderDataValueArea(listname, 2, 0, 10, callback2)
  if ret == ErrorCode.OK then
    self:Log("getlistCache  = ", listname, caches)
  else
    self:SetIsSuccessEx(false)
  end
end

function CloudSeverAction:getOrderDataIndexArea(listname)
  local function callback(ret, k, v, ix)
    self:Log("getOrderDataIndexArea ", ret, v, k, ix)
  end
  
  local ret, caches = GameVM.CloudSever:getOrderDataIndexArea(listname, 3, callback)
  if ret == ErrorCode.OK then
    self:Log("getlistCache  = ", listname, caches)
  else
    self:SetIsSuccessEx(false)
  end
end

function CloudSeverAction:UpdateGlobalAsync()
  local function callback(ret, key, value)
    if ret == 0 then
      print("\230\156\137\229\134\178\231\170\129\239\188\140\232\191\153\230\152\175\230\149\176\230\141\174\229\186\147\233\135\140\230\156\128\230\150\176\231\154\132\229\128\188", value)
      
      value = value + 1
      return value
    elseif ret == 2 then
      print("\230\136\144\229\138\159\239\188\140\230\155\180\230\150\176\229\144\142\231\154\132\229\128\188 ", value)
    end
  end
  
  local ret = CloudSever:UpdateDataListByKey("list", "score", callback)
  if ret == ErrorCode.OK then
  end
end

function CloudSeverAction:OnFinish()
end
