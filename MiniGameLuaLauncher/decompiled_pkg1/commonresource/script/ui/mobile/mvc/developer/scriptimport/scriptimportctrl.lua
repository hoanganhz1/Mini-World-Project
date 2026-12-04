local ScriptImportCtrl = Class("ScriptImportCtrl")
local instance

function ScriptImportCtrl:GetInst()
  if instance == nil then
    instance = ClassList.ScriptImportCtrl.instance()
  end
  return instance
end

function ScriptImportCtrl:Init()
  self.define = {}
  self.data = {}
  self.data.filename = ""
  self.data.filedata = ""
  self.data.callback = nil
end

function ScriptImportCtrl:LoadScript()
  local filename = gFuncGetOpenFileName(0)
  self:Reflash()
  self.data.filename = filename
  self:ReadFile(filename)
  self:Format2Utf8()
  return self.data.filedata
end

function ScriptImportCtrl:GetScriptData()
  return self.data.filedata
end

function ScriptImportCtrl:Reflash()
  self.data.filedata = ""
  self.data.filename = ""
  self.data.callback = nil
end

function ScriptImportCtrl:ReadFile(filename)
  print("ScriptImportCtrl:ReadFile: filename = ", filename)
  self.data.filedata = ""
  if filename and filename ~= "" then
    local f = io.open(filename, "r")
    if f then
      self.data.filedata = f:read("*a")
      f:close()
    end
    print("self.data.filedata:")
    print(self.data.filedata)
  end
  return self.data.filedata
end

function ScriptImportCtrl:Format2Utf8()
  self.data.filedata = gFunc_AnsiToUTF8(self.data.filedata)
end
