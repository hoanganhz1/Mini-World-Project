DecryptClass = {}

function DecryptClass:ctor()
end

function DecryptClass:decrypt(pIsNeedDelHeader)
  local content = self:__load()
  local len = string.len(content)
  if len and 0 < len then
    content = xxtea.decrypt(content, len, "b64")
  end
  if pIsNeedDelHeader then
    content = ScriptSupportCtrl:destroyScriptCode(content)
  end
  self:__save(content)
end

function DecryptClass:decryptWWWdata()
  local content = self:__load()
  local len = string.len(content)
  if content and 32 < #content then
    local md5 = string.sub(content, 1, 32)
    local b64 = string.sub(content, 33)
    if 0 < #b64 and md5 == g_recharge_md5_related.md5sum(b64, #b64) then
      local str = xxtea.decrypt_unzip(b64, string.len(b64), "b64")
      if str then
        self:__save(str)
        return
      end
    end
  end
  if string.len(content) > 0 then
    local str = xxtea.decrypt_unzip(content, string.len(content), "b64")
    if str then
      self:__save(str)
      return
    end
  end
end

function DecryptClass:__load()
  local content
  local filedata = io.open(LuaInterface:getStdioRoot() .. "res/ui/mobile/codeInjectionDebugHelp/ssDecrypt/srcCodeTmp.lua", "r")
  if filedata then
    content = filedata:read("*a")
    filedata:close()
  end
  return content
end

function DecryptClass:__save(content)
  if content then
    local filedata = io.open(LuaInterface:getStdioRoot() .. "res/ui/mobile/codeInjectionDebugHelp/ssDecrypt/destCodeTmp.lua", "w")
    if filedata then
      filedata:write(content)
      filedata:close()
    end
  end
end
