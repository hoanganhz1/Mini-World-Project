PackContainerDemo = ClassNative("PackContainerDemo", PackContainerLuaBase)

function PackContainerDemo:extendFunc1(self)
  print("PackContainerDemo:extendFunc1")
end

function PackContainerDemo:extendFunc2(self)
  print("PackContainerDemo:extendFunc2")
end

function PackContainerDemo:getGridCount_callback(pContent)
  print("PackContainerDemo:getGridCount_callback")
  return baseReturn
end

local contain = PackContainerDemo.new(30, DEMO_PACK_CONTAINER_INDEX, CurMainPlayer)
local t = {
  1,
  2,
  3
}
local jsonvalue = jsonxxValue.toJsonxx(t)
contain:addItemLua(3555, 1, 1, nil, "", jsonvalue)
CurMainPlayer:getBackPack():attachContainer(contain)
contain:extendFunc2()
contain:getGridCount()
