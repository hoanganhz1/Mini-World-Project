if not SandboxClass then
  assert(false)
  return
end
local BlockMaterialFactory = SandboxClass:Class("BlockMaterialFactory")

function BlockMaterialFactory:__initRegisterNewBlockFunc()
  self.blockInstanceList = {}
  self.ConfigNewBlockList = {}
end

function BlockMaterialFactory:destroy()
end

function BlockMaterialFactory:constructor()
  self.registerBlockList = {}
  self:__initRegisterNewBlockFunc()
end

function BlockMaterialFactory:regBlock(blockName, blockPath)
  self.ConfigNewBlockList[blockName] = blockPath
end

function BlockMaterialFactory:checkCanGenerateBlockByLua(resid)
  local def = BlockDefCsv:get(resid, false)
  if def and self.ConfigNewBlockList[def.Type] then
    return true
  end
  return false
end

function BlockMaterialFactory:generateBlock(resid)
  local def = BlockDefCsv:get(resid, false)
  if def then
    local path = self.ConfigNewBlockList[def.Type]
    if path then
      local mtl = NewBlockMaterial:new()
      mtl:setTypeName(def.Type)
      mtl:setScript(path, resid)
      return mtl
    end
  end
  return nil
end

function BlockMaterialFactory:insertBlockInstance(name, instance)
  if name and instance then
    self.blockInstanceList[name] = instance
  end
end

function BlockMaterialFactory:getBlockInstance(name)
  return self.blockInstanceList[name]
end

_G.LuaBlockMaterialFactory = SandboxClass.BlockMaterialFactory:new()
