EditorPCControlLuaImpl = ClassNative("EditorPCControlLuaImpl", EditorPCControlLuaBase)

function EditorPCControlLuaImpl:CreatePCControl()
  print("EditorPCControlLuaImpl:CreatePCControl:")
  return EditorPCControlLuaImpl.new()
end
