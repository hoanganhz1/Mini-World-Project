local AINodeInterface = ClassEx("AINodeInterface")
local instance

function AINodeInterface:GetInst()
  if instance == nil then
    instance = ClassList.AINodeInterface.instance()
  end
  return instance
end

function AINodeInterface:Init(param)
end

function AINodeInterface:IsCompositNode(NodeType)
  if not NodeType then
    return false
  end
  if NodeType == AIDefine.NodeType.Sequence or NodeType == AIDefine.NodeType.Selector or NodeType == AIDefine.NodeType.Parallel then
    return true
  end
  return false
end

function AINodeInterface:IsDecoratorNode(NodeType)
  if not NodeType then
    return false
  end
  return NodeType == AIDefine.NodeType.Decorator
end

function AINodeInterface:IsTaskNode(NodeType)
  if not NodeType then
    return false
  end
  if NodeType == AIDefine.NodeType.TaskLua or NodeType == AIDefine.NodeType.TaskCpp then
    return true
  end
  return false
end

function AINodeInterface:IsCppTaskNode(NodeType)
  if not NodeType then
    return false
  end
  return NodeType == AIDefine.NodeType.TaskCpp
end

function AINodeInterface:IsLuaTaskNode(NodeType)
  if not NodeType then
    return false
  end
  return NodeType == AIDefine.NodeType.TaskLua
end

function AINodeInterface:IsLuaEventNode(BlockType)
  if not BlockType then
    return false
  end
  return BlockType == AIDefine.AIBlockType.Event
end

function AINodeInterface:IsOutputer(NodeType)
  if NodeType and NodeType == AIDefine.NodeType.Outputer then
    return true
  end
  return false
end

function AINodeInterface:IsVariable(BlockType)
  if BlockType and BlockType == AIDefine.AIBlockType.Variable then
    return true
  end
  return false
end

function AINodeInterface:IsMapVariable(BlockType)
  if BlockType and BlockType == AIDefine.AIBlockType.MapVar then
    return true
  end
  return false
end

function AINodeInterface:IsArgumentNode(NodeType)
  if NodeType and NodeType == AIDefine.NodeType.Argument then
    return true
  end
  return false
end

function AINodeInterface:IsGroupVarType(varType)
  local cfg = AIDefine.VarDatacfg[varType]
  if cfg and cfg.isgroup then
    return true
  end
  return false
end

function AINodeInterface:IsNodeSetVariable(nodeID)
  local nodeproxy = AITaskProxy.AITaskMethod[nodeID]
  local methodtype = nodeproxy and nodeproxy.Type or nil
  if methodtype and methodtype == AIDefine.TaskMethodType.SetVariable then
    return true
  end
  return false
end

function AINodeInterface:IsNodeLastParamSetVariable(nodeID)
  local nodeproxy = AITaskProxy.AITaskMethod[nodeID]
  local methodtype = nodeproxy and nodeproxy.Type or nil
  if methodtype and methodtype == AIDefine.TaskMethodType.LastParamSetVariable then
    return true
  end
  return false
end

function AINodeInterface:IsNodeCallAPI(nodeID)
  local nodeproxy = AITaskProxy.AITaskMethod[nodeID]
  local methodtype = nodeproxy and nodeproxy.Type or nil
  if methodtype and methodtype == AIDefine.TaskMethodType.CallAPI then
    return true
  end
  return false
end
