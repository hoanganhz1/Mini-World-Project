FuncInfoAnalyse = ClassNative("FuncInfoAnalyse")

function FuncInfoAnalyse:ctor(pCFuncDecalre)
  self.m_CFuncDecalre = pCFuncDecalre
  self.m_return = nil
  self.m_paramsType = {}
  self.m_paramsValue = {}
  self:init()
end

function FuncInfoAnalyse:init()
  local returnTmp = self.m_CFuncDecalre:gsub("*([%p%w]+%s*%()", "* %1"):gsub("&([%p%w]+%s*%()", "& %1")
  self.m_return = returnTmp:gsub("(.+)%s+[%w%p]+%s*%(.*", "%1")
  local s = self.m_CFuncDecalre:gsub("^.+%((.*)%).*$", "%1")
  s = s .. ","
  while s:len() > 1 and s:find(",") do
    local n = s:find(",")
    local uin = s:sub(1, n - 1)
    s = s:sub(n + 1, -1)
    if uin:gsub("%s", "") ~= "" then
      uin = uin:gsub("%s*=%s*%w+$", ""):gsub("%s+$", "")
      local _type = uin:gsub("^%s*(.+[%s%*&]+)[%w%p]+$", "%1")
      table.insert(self.m_paramsType, _type)
      local _value = uin:gsub("^%s*.+[%s%*&]+([%w%p]+)$", "%1")
      table.insert(self.m_paramsValue, _value)
    end
  end
end

function FuncInfoAnalyse:Param2Code()
  local paramCreateCode = ""
  for k, v in pairs(self.m_paramsType) do
    local code = self:getParamTypeModString(v, self.m_paramsValue[k], #self.m_paramsType)
    paramCreateCode = paramCreateCode .. "." .. code
  end
  return paramCreateCode
end

function FuncInfoAnalyse:Return2Code()
  return self:getReturnTypeModString()
end

function FuncInfoAnalyse:getParamTypeType(pParamType)
  local isPtr = pParamType:find("*")
  local isRef = pParamType:find("&")
  local bigType = "nomal"
  if isPtr then
    bigType = "pointer"
  elseif isRef then
    bigType = "ref"
  end
  local smallType = "userdata"
  local s = pParamType:gsub("%s*const%s+", ""):gsub("*", ""):gsub("&", ""):gsub("std::string", "string"):gsub("%s", "")
  local smallTypes = {
    number = {
      int = true,
      float = true,
      double = true,
      short = true,
      long = true,
      longlong = true
    },
    string = {string = true, char = true},
    bool = {bool = true, boolean = true},
    void = {void = true}
  }
  for k, v in pairs(smallTypes) do
    if v[s] then
      smallType = k
      break
    end
  end
  if s == "" then
    smallType = "void"
  end
  return bigType, smallType
end

function FuncInfoAnalyse:getParamTypeModString(pParamType, pParamValue, pAllParamCount)
  local flag = 1 < pAllParamCount and 2 or 1
  local allmods = {
    num = {
      "SetData_Number(#value#)",
      "SetData_Number(\"#value#\",#value#)"
    },
    string = {
      "SetData_String(#value#)",
      "SetData_String(\"#value#\",#value#)"
    },
    bool = {
      "SetData_Bool(#value#)",
      "SetData_Bool(\"#value#\",#value#)"
    },
    userdataPoint = {
      "SetData_Userdata(\"#type#\",#value#)",
      "SetData_Userdata(\"#type#\",\"#value#\",#value#)"
    },
    userdataPointEx = {
      "SetData_Userdata(\"userdata\",#value#)",
      "SetData_Userdata(\"userdata\",\"#value#\",#value#)"
    },
    userObjectRef = {
      "SetData_UserObject(#value#)",
      "SetData_UserObject(\"#value#\",#value#)"
    },
    userObjectRefEx = {
      "SetData_UserObject(#value#)",
      "SetData_UserObject(\"#value#\",#value#)"
    }
  }
  local types2mods = {
    nomal_number = allmods.num[flag],
    pointer_number = allmods.userdataPointEx[flag],
    ref_number = allmods.userObjectRefEx[flag],
    nomal_string = allmods.string[flag],
    pointer_string = allmods.string[flag],
    ref_string = allmods.string[flag],
    nomal_bool = allmods.bool[flag],
    pointer_bool = allmods.userdataPointEx[flag],
    ref_bool = allmods.userObjectRefEx[flag],
    nomal_void = "",
    pointer_void = allmods.userdataPointEx[flag],
    ref_void = "",
    nomal_userdata = allmods.userObjectRef[flag],
    pointer_userdata = allmods.userdataPoint[flag],
    ref_userdata = allmods.userObjectRef[flag]
  }
  local type1, type2 = self:getParamTypeType(pParamType)
  local types = type1 .. "_" .. type2
  local strMod = types2mods[types] or ""
  local type_ = pParamType:gsub("*", ""):gsub("&", ""):gsub("%s", "")
  strMod = strMod:gsub("#value#", pParamValue):gsub("#type#", type_)
  return strMod
end

function FuncInfoAnalyse:getReturnTypeModString()
  local allmods = {
    num = [[
	if (result.IsSuccessed())
	{
		return #type#(result.GetData_Number());
	}
	return 0;]],
    bool = [[
	if (result.IsSuccessed())
	{
		return result.GetData_Bool();
	}
	return false;
	]],
    userdata = [[
	if (result.IsSuccessed())
	{
		return dynamic_cast<#type#>(result.GetData_Userdata("#onlytype#""));
	}
	return nullptr;
	]],
    userdata1 = [[
	if (result.IsSuccessed())
	{
		return dynamic_cast<#type#>(result.GetData_Userdata("userdata"));
	}
	return nullptr;
	]],
    string1 = [[
	if (result.IsSuccessed())
	{
		return result.GetData_String();
	}
	return NULL;
	]],
    string2 = [[
	if (result.IsSuccessed())
	{
		return result.GetData_String();
	}
	return "";
	]],
    object = [[
	if (result.IsSuccessed())
	{
		return result.GetData_UserObject<#onlytype#>();
	}
	return #onlytype#();
	]],
    ref = [[
	if (result.IsSuccessed())
	{
		return dynamic_cast<#type#>(result.GetData_Ref("#onlytype#"));
	}
	return NULL;
	]]
  }
  local types2mods = {
    nomal_number = allmods.num,
    nomal_bool = allmods.bool,
    nomal_string = allmods.string2,
    pointer_string = allmods.string1,
    pointer_userdata = allmods.ref,
    nomal_userdata = allmods.object
  }
  local type1, type2 = self:getParamTypeType(self.m_return)
  if type2 == "void" then
    return ""
  end
  local types = type1 .. "_" .. type2
  local strMod = types2mods[types]
  if strMod == nil then
    print("please support this return type:", self.m_return)
    strMod = allmods.userdata
  end
  local onlytype = self.m_return:gsub("%s", ""):gsub("&", ""):gsub("*", "")
  strMod = strMod:gsub("#type#", self.m_return):gsub("#onlytype#", onlytype)
  return strMod
end

AutoCreateCode = ClassNative("AutoCreateCode")

function AutoCreateCode:ctor()
  self.m_fileHandle = 0
  self.m_containVirtualLine = {}
end

function AutoCreateCode:GetNeedLine(pContainStrs, pButStrs)
  pButStrs = pButStrs or {}
  for line in io.lines(LuaInterface:getStdioRoot() .. "res/ui/mobile/codeInjectionDebugHelp/autoCreateCode/srcCodeTmp.lua") do
    for k, v in pairs(pContainStrs) do
      if string.find(line, v) ~= nil then
        local isBut = false
        for kk, vv in pairs(pButStrs) do
          if string.find(line, vv) ~= nil then
            isBut = true
            break
          end
        end
        if not isBut then
          table.insert(self.m_containVirtualLine, line)
        end
        break
      end
    end
  end
end

function AutoCreateCode:WriteFileBegain(pIsNeedClear)
  local mode = pIsNeedClear and "w" or "a"
  self.m_fileHandle = io.open(LuaInterface:getStdioRoot() .. "res/ui/mobile/codeInjectionDebugHelp/autoCreateCode/destCodeTmp.lua", mode)
end

function AutoCreateCode:WriteLine(...)
  local args = {
    ...
  }
  pContent = table.concat(args)
  pContent = pContent .. "\n"
  self.m_fileHandle:write(pContent)
end

function AutoCreateCode:WriteFileEnd()
  if self.m_fileHandle then
    self.m_fileHandle:close()
  end
end

function AutoCreateCode:SimpleWrite(pContent, pIsNeedClear)
  self:WriteFileBegain(pIsNeedClear)
  self:WriteLine(pContent)
  self:WriteFileEnd()
end

function AutoCreateCode:ClearFile()
  self:SimpleWrite("  ", true)
end

AutoCreateCodeC2Lua = ClassNative("AutoCreateCodeC2Lua", AutoCreateCode)
AutoCreateCodeC2Lua.luaCallBack_suffix = "_callBack"

function AutoCreateCodeC2Lua:ctor(pLuaClassName, psrcCClassName, pdestCClassName)
  AutoCreateCode.ctor(self)
  self.m_luaClassName = pLuaClassName
  self.m_srcCClassName = psrcCClassName
  self.m_destCClassName = pdestCClassName
  self.m_onlyInterfaces = {}
  self:init()
end

function AutoCreateCodeC2Lua:CreateVirtualDeclare()
  self:WriteFileBegain(false)
  self:WriteLine("/////////////////////\229\159\186\231\177\187\232\153\154\229\135\189\230\149\176////////////////////////")
  for k, v in pairs(self.m_containVirtualLine) do
    self:WriteLine(v .. ";")
  end
  self:WriteFileEnd()
end

function AutoCreateCodeC2Lua:CreateVirtualImplement()
  self:WriteFileBegain(false)
  self:WriteLine("/////////////////////\229\159\186\231\177\187\232\153\154\229\135\189\230\149\176\229\174\158\231\142\176////////////////////////")
  for k, v in pairs(self.m_containVirtualLine) do
    local modStr = "\tMNSandbox::SandboxResult result = Event().Emit(\"#FuncName#\",MNSandbox::SandboxContext(this)#paramCode#);"
    local funcName = string.gmatch(v, "(%w+)%s*%(")()
    local s = v:gsub("*([%p%w]+%s*%()", "* %1"):gsub("&([%p%w]+%s*%()", "& %1")
    s = string.gsub(s, "%s+([%p%w]+)%s*%(", " " .. self.m_destCClassName .. "::%1(")
    s = string.gsub(s, "%s*virtual%s+", "")
    self:WriteLine(s)
    self:WriteLine("{")
    local paramAnalyse = FuncInfoAnalyse.new(s)
    local paramCode = paramAnalyse:Param2Code()
    modStr = modStr:gsub("#FuncName#", funcName):gsub("#paramCode#", paramCode)
    self:WriteLine(modStr)
    local returnCode = paramAnalyse:Return2Code()
    self:WriteLine(returnCode)
    self:WriteLine("}")
    self:WriteLine(" ")
  end
  self:WriteFileEnd()
end

function AutoCreateCodeC2Lua:CreateVirtualBaseDeclare()
  self:WriteFileBegain(false)
  self:WriteLine("/////////////////////\231\187\153lua\232\176\131\231\136\182\231\177\187\232\153\154\229\135\189\230\149\176\229\163\176\230\152\142////////////////////////")
  for k, v in pairs(self.m_containVirtualLine) do
    if not self.m_onlyInterfaces[v] then
      local s = string.gsub(v, "(%s[%p%w]+)%(", "%1Base(")
      s = string.gsub(s, "%s*virtual%s+", "")
      self:WriteLine(s .. ";")
    end
  end
  self:WriteFileEnd()
end

function AutoCreateCodeC2Lua:CreateVirtualBaseImplement()
  self:WriteFileBegain(false)
  self:WriteLine("/////////////////////\231\187\153lua\232\176\131\231\136\182\231\177\187\232\153\154\229\135\189\230\149\176\229\174\158\231\142\176////////////////////////")
  for k, v in pairs(self.m_containVirtualLine) do
    if not self.m_onlyInterfaces[v] then
      local funcName = string.gmatch(v, "(%w+)%s*%(")()
      local s = v:gsub("*([%p%w]+%s*%()", "* %1"):gsub("&([%p%w]+%s*%()", "& %1")
      s = string.gsub(s, "%s+([%p%w]+)%s*%(", " " .. self.m_destCClassName .. "::%1Base(")
      s = string.gsub(s, "%s*virtual%s+", "")
      self:WriteLine(s)
      self:WriteLine("{")
      s = s:gsub("*", ""):gsub("&", ""):gsub("const", ""):gsub("(%s*=%s*%w+)", "")
      s = string.gsub(s, ".*%((.*)%)", "%1")
      s = s .. ","
      s = string.gsub(s, "%s*[%w%p]+%s+(%w+%s*,)%s*", "%1")
      s = string.sub(s, 1, -2)
      local funcParam = "(" .. s .. ")"
      self:WriteLine("\treturn ", self.m_srcCClassName, "::", funcName, funcParam, ";")
      self:WriteLine("}")
      self:WriteLine(" ")
    end
  end
  self:WriteFileEnd()
end

function AutoCreateCodeC2Lua:AutoCreateLuaCode()
  self:WriteFileBegain(false)
  local luaClassAndCtor = "#ClassName# = ClassNative('#ClassName#',function(\229\143\130\230\149\176)\n\treturn #CClass#:new(\229\143\130\230\149\176);\n end)\n\nlocal __private = {};\n\nfunction #ClassName#:ctor()\n\t__private.autoBindCallBack(self)\nend\n\n\t"
  luaClassAndCtor = luaClassAndCtor:gsub("#ClassName#", self.m_luaClassName):gsub("#CClass#", self.m_destCClassName)
  self:WriteLine("-----------------------lua_lua_lua-----------------------")
  self:WriteLine(luaClassAndCtor)
  self:WriteLine("-----------------------lua callBack-----------------------")
  for k, v in pairs(self.m_containVirtualLine) do
    local funcName = string.gmatch(v, "(%w+)%s*%(")()
    self:WriteLine("function ", self.m_luaClassName, ":", funcName .. AutoCreateCodeC2Lua.luaCallBack_suffix, "(pContent)")
    if not self.m_onlyInterfaces[v] then
      self:WriteLine("\tlocal param = pContent:GetParamData()")
      local paramCount = 0
      local funcParam = "()"
      local s = v
      s = s:gsub("*", ""):gsub("&", ""):gsub("const", ""):gsub("(%s*=%s*%w+)", "")
      s = string.gsub(s, ".*%((.*)%)", "%1")
      local tmpStr = string.gsub(s, "%s", "")
      if tmpStr == "" then
        paramCount = 0
        funcParam = "()"
      else
        local _, count = string.gsub(s, ",", ";")
        if 0 < count then
          paramCount = 2
          s = s .. ","
          s = string.gsub(s, "%s*[%w%p]+%s+(%w+%s*,)%s*", "param%.%1")
          s = string.sub(s, 1, -2)
          funcParam = "(" .. s .. ")"
        else
          paramCount = 1
          funcParam = "(param)"
        end
      end
      self:WriteLine("\treturn ", "self:", funcName .. "Base" .. funcParam, ";")
    end
    self:WriteLine("end")
    self:WriteLine(" ")
  end
  local luaBindBegain = [[
---------------------------private------------------------------	
function __private.autoBindCallBack(self)
	local schedulerName = {
	]]
  local luaBindEnd = [[
	}

	for k,v in pairs(schedulerName) do
		local __callfuncName = v..'_callBack'
		if self[__callfuncName] and type(self[__callfuncName]) == 'function'  then
			SandboxLua.eventDispatcher:CreateEvent(self, v)
			SandboxLua.eventDispatcher:SubscribeEvent(self, v,self,function(pContent)
				return self[__callfuncName](self,pContent);
			 end)
		else
			error('#luaBaseClass# not find callback function',v);
		end
	end
	
end

	]]
  luaBindEnd = luaBindEnd:gsub("#luaBaseClass#", self.m_luaClassName)
  self:WriteLine(luaBindBegain)
  for k, v in pairs(self.m_containVirtualLine) do
    local funcName = string.gmatch(v, "(%w+)%s*%(")()
    self:WriteLine("\t", "'", funcName, "',")
  end
  self:WriteLine(luaBindEnd)
  self:WriteFileEnd()
end

function AutoCreateCodeC2Lua:AutoCreateLuaCodeCallNames()
  self:WriteFileBegain(false)
  self:WriteLine("-----------------------lua names-----------------------")
  self:WriteLine("{")
  for k, v in pairs(self.m_containVirtualLine) do
    local funcName = string.gmatch(v, "(%w+)%s*%(")()
    self:WriteLine("\t", "'", funcName, "',")
  end
  self:WriteLine("}")
  self:WriteFileEnd()
end

function AutoCreateCodeC2Lua:AutoCreateAll()
  self:CreateVirtualDeclare()
  self:CreateVirtualBaseDeclare()
  self:CreateVirtualImplement()
  self:CreateVirtualBaseImplement()
  self:AutoCreateLuaCode()
end

function AutoCreateCodeC2Lua:ListAllParam()
  local allParams = {}
  self:WriteFileBegain(false)
  for k, v in pairs(self.m_containVirtualLine) do
    local paramAnalyse = FuncInfoAnalyse.new(v)
    for kk, vv in pairs(paramAnalyse.m_paramsType) do
      local _type = vv:gsub("::", ""):gsub("%s", "")
      allParams[_type] = vv
    end
  end
  self:WriteLine("-----------------------all c++ param type-----------------------")
  for k, v in pairs(allParams) do
    self:WriteLine(v)
    self:WriteLine(" ")
  end
  self:WriteFileEnd()
end

function AutoCreateCodeC2Lua:init()
  self:GetNeedLine({"virtual"})
  for k, v in pairs(self.m_containVirtualLine) do
    local s = string.gsub(v, "^%s*(.+%)).*", "%1"):gsub("%)%s*override", "%)")
    s = s:gsub("%s*=%s*[%w%p]+%([^)]*%)", ""):gsub("(%s*=[^,]+)([,)])", "%2")
    local n = string.find(v, "%)%s*=%s*0")
    if n then
      self.m_onlyInterfaces[s] = true
      print("onlyInterface:", s)
    end
    self.m_containVirtualLine[k] = s
  end
end
