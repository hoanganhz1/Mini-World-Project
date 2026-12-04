SimpleTestProject = {
  Name = "\232\161\140\228\184\186\230\160\145_\233\184\161",
  Desc = "xxxx",
  uin = 1112450329,
  uuid = "1112450329_123456789_1",
  CreateTime = 1569874562,
  ModifyTime = 1569874562,
  libdir = AIDefine.ProjLib.Main,
  rootnode = {
    Type = AIDefine.NodeType.Root,
    uuid = "123456789_1",
    children = {
      {
        BlockType = AIDefine.AIBlockType.Combine,
        Type = AIDefine.NodeType.Sequence,
        Name = "Sequence",
        uuid = "123456789_2",
        messages = {
          msg = "\230\137\147\230\150\173\231\177\187\229\158\139\228\184\186%1",
          args = {
            {
              InputType = AIDefine.InputType.Value,
              Value = 1,
              ValueType = AIDefine.ValueType.Number,
              CheckId = 1001,
              innerOutputer = nil
            }
          }
        },
        children = {
          {
            BlockType = AIDefine.AIBlockType.Combine,
            Type = AIDefine.NodeType.Sequence,
            Name = "Sequence",
            uuid = "123456789_4",
            messages = {
              msg = "\230\137\147\230\150\173\231\177\187\229\158\139\228\184\186%1",
              args = {
                {
                  InputType = AIDefine.InputType.Value,
                  Value = 2,
                  ValueType = AIDefine.ValueType.Number,
                  CheckId = 1001,
                  innerOutputer = nil
                }
              }
            },
            children = {
              {
                BlockType = AIDefine.AIBlockType.Action,
                Type = AIDefine.NodeType.TaskCpp,
                Name = "GoToPosition",
                uuid = "123456789_9",
                TaskId = 1000002,
                messages = {
                  msg = "\231\167\187\229\138\168\229\136\176\228\189\141\231\189\174%1",
                  args = {
                    {
                      InputType = AIDefine.InputType.Value,
                      Value = {
                        x = 10,
                        y = 10,
                        z = 10
                      },
                      ValueType = AIDefine.ValueType.Vector3,
                      CheckId = 1001,
                      innerOutputer = nil
                    }
                  }
                }
              },
              {
                BlockType = AIDefine.AIBlockType.Action,
                Type = AIDefine.NodeType.TaskCpp,
                Name = "Wait",
                uuid = "123456789_11",
                TaskId = 1000003,
                messages = {
                  msg = "\231\173\137\229\190\133 %1 \231\167\146",
                  args = {
                    {
                      InputType = AIDefine.InputType.Value,
                      Value = 100,
                      ValueType = AIDefine.ValueType.Number,
                      CheckId = 1001,
                      innerOutputer = {
                        uuid = 10002,
                        InputType = AIDefine.InputType.Value,
                        Value = 0,
                        ValueType = AIDefine.ValueType.Number,
                        CheckId = 1001,
                        outerArg = nil,
                        ActionName = nil,
                        messages = {
                          msg = "A %1 \229\138\160\228\184\138 B %1",
                          args = {
                            {
                              InputType = AIDefine.InputType.Value,
                              Value = 100,
                              ValueType = AIDefine.ValueType.Number,
                              CheckId = 1001,
                              innerOutputer = nil
                            },
                            {
                              InputType = AIDefine.InputType.Value,
                              Value = 100,
                              ValueType = AIDefine.ValueType.Number,
                              CheckId = 1001,
                              innerOutputer = nil
                            }
                          }
                        }
                      }
                    }
                  }
                }
              }
            }
          },
          {
            BlockType = AIDefine.AIBlockType.Action,
            Type = AIDefine.NodeType.TaskLua,
            Name = "BTNodeTaskLua",
            Script = "BTTask_faceWorldPos",
            uuid = "123456789_5",
            TaskId = 1000004,
            messages = {
              msg = "\228\189\191\233\157\162\229\144\145\228\184\150\231\149\140\228\184\173\231\154\132\228\189\141\231\189\174%1",
              args = {
                {
                  InputType = AIDefine.InputType.Value,
                  Value = {
                    x = 10,
                    y = 20,
                    z = 30
                  },
                  ValueType = AIDefine.ValueType.Table,
                  CheckId = 1001,
                  innerOutputer = nil
                }
              }
            }
          }
        }
      }
    }
  },
  SerializeMembers = {
    "Name",
    "Desc",
    "uin",
    "uuid",
    "CreateTime",
    "ModifyTime",
    "rootnode"
  }
}
local AIProject = ClassEx("AIProject")

function AIProject:Init(param)
  self.SerializeMembers = {
    "uin",
    "uuid",
    "Name",
    "Desc",
    "Class",
    "CreateTime",
    "ModifyTime",
    "CreateIndex",
    "rootnode",
    "topNodeDB",
    "Position",
    "commentsArray",
    "Scale"
  }
  self.uin = param.uin
  self.uuid = nil
  self.libdir = nil
  self.projectdir = nil
  self.topNodeDB = {}
  self.NodeDB = {}
  self.rootnode = nil
  self:CreateBlackBoard()
  self.rootnodeUUID = "1000000_1"
  self.rootnodeRunSort = 1
  self.Name = "\232\161\140\228\184\186\230\160\145"
  self.Class = AIDefine.ProjectClass.User
  self.CreateTime = 0
  self.ModifyTime = 0
  self.CreateIndex = 0
  self.commentsArray = {}
  self.Position = {x = 0, y = 0}
  self.Scale = 1
  self:CreateRootNode()
end

function AIProject:OnLoaded()
  self:LoadBlackBoard()
  self:AddNodeToNodeDB(self.rootnode)
end

function AIProject:OnCreated()
  self:CreateBlackBoard()
  self:SaveBlackBoard()
  self:AddNodeToNodeDB(self.rootnode)
end

function AIProject:OnSave()
  self:SaveBlackBoard()
end

function AIProject:OnDeleted()
end

function AIProject:Reload()
  self.NodeDB = {}
  self:LoadBlackBoard()
  self:AddNodeToNodeDB(self.rootnode)
  for _, topNode in pairs(self.topNodeDB) do
    self:AddNodeToNodeDB(topNode)
  end
end

function AIProject:ToTable()
  local rootnodecfg = self.rootnode:ToTable()
  return GetInst("AIFileManager"):SerializeToTable(self)
end

function AIProject:ToJson()
  local json = GetInst("AIFileManager"):SerializeToJson(self)
  return json
end

function AIProject:InitFromTable(tablecfg, mode)
  if not tablecfg then
    return false
  end
  if not tablecfg.rootnode then
    return false
  end
  mode = mode or AIDefine.ProjectCopyMode.Init
  self:CopyMember(tablecfg, self, mode)
  for _, cfg in pairs(tablecfg.topNodeDB or {}) do
    self:CreateTopNode(cfg)
  end
  local ret = self.rootnode:InitFromTable(tablecfg.rootnode, mode)
  if ret then
    self.rootnode:SetRunSort(self.rootnodeRunSort)
  end
  return ret
end

function AIProject:ConstructTreeFromTable(tablecfg)
  if not tablecfg then
    return false
  end
  if not tablecfg.rootnode then
    return false
  end
  local mode = AIDefine.ProjectCopyMode.Init
  self:CopyMember(tablecfg, self, mode)
  return self.rootnode:ConstructTreeFromTable(tablecfg.rootnode)
end

function AIProject:CopyMember(src, desc, mode)
  if mode and mode == AIDefine.ProjectCopyMode.Init then
    desc.Name = src.Name or desc.Name
    desc.uuid = src.uuid or desc.uuid
    desc.Class = src.Class or desc.Class
    desc.rootnodeUUID = src.rootnodeUUID or desc.rootnodeUUID
    desc.CreateTime = src.CreateTime or desc.CreateTime
    desc.ModifyTime = src.ModifyTime or desc.ModifyTime
    desc.CreateIndex = src.CreateIndex or desc.CreateIndex
    desc.projectdir = src.projectdir or desc.projectdir
    desc.libdir = src.libdir or desc.libdir
  end
  if src.Position then
    desc.Position = UgcDeepCopy(src.Position)
  end
  desc.commentsArray = {}
  for index, value in ipairs(src.commentsArray or {}) do
    local element = {
      id = value.id,
      status = value.status,
      typ = value.typ,
      createComments = value.createComments,
      text = value.text,
      x = value.x,
      y = value.y,
      width = value.width,
      height = value.height
    }
    if mode == AIDefine.ProjectCopyMode.Copy then
      element.id = GetInst("AIUUIDManager"):GenBlackBoardUUID()
    end
    desc.commentsArray[index] = element
  end
  desc.Scale = src.Scale or desc.Scale
end

function AIProject:SetLibDir(libdir, projectdir)
  self.libdir = libdir
  if projectdir then
    self.projectdir = projectdir
  else
    self.projectdir = libdir .. "/" .. self.uuid
  end
end

function AIProject:GetLibDir()
  return self.libdir
end

function AIProject:GetProjectDir()
  return self.projectdir
end

function AIProject:GetUUID()
  return self.uuid
end

function AIProject:GetRootNode()
  return self.rootnode
end

function AIProject:GetTopNodes()
  return self.topNodeDB
end

function AIProject:SetName(name)
  if not name then
    return false
  end
  if name == "" then
    return false
  end
  self.Name = name
  return true
end

function AIProject:SetCreateTime(time)
  self.CreateTime = time
end

function AIProject:SetModifyTime(time)
  self.ModifyTime = time
end

function AIProject:SetCreateIndex(index)
  self.CreateIndex = index
end

function AIProject:SetClass(class)
  self.Class = class
end

function AIProject:GetClass()
  return self.Class
end

function AIProject:CreateTopNode(cfg)
  local node = self:NewNodeFromCfg(cfg)
  if not node or not node.uuid then
    return nil
  end
  self.topNodeDB[node.uuid] = node
  self:AddNodeToNodeDB(node)
  return node
end

function AIProject:CreateNode(cfg, parent)
  if not parent then
    return nil
  end
  local node = self:NewNodeFromCfg(cfg)
  if not node or node.uuid then
    return nil
  end
  return node
end

function AIProject:DeleteNode(node)
  if not node then
    return
  end
  if self.topNodeDB[node.uuid] then
    self.topNodeDB[node.uuid] = nil
  end
  self:DeleteNodeFromNodeDB(node)
  if node.SetParent then
    node:SetParent(nil)
  end
  node = nil
end

function AIProject:DeleteNodeByUUID(uuid)
  local node = self:FindNodeFast(uuid)
  self:DeleteNode(node)
end

function AIProject:DeleteNodeFromNodeDB(node)
  if not node then
    return false
  end
  self.NodeDB[node.uuid] = nil
  if node.children then
    for i = 1, #node.children do
      self:DeleteNodeFromNodeDB(node.children[i])
    end
  end
  if node.Decorators then
    for i = 1, #node.Decorators do
      self:DeleteNodeFromNodeDB(node.Decorators[i])
    end
  end
  if node.messages and node.messages.args then
    for i = 1, #node.messages.args do
      self:DeleteNodeFromNodeDB(node.messages.args[i])
    end
  end
  if node.innerOutputer then
    self:DeleteNodeFromNodeDB(node.innerOutputer)
  end
end

function AIProject:AddNodeToNodeDB(node)
  if not node then
    return false
  end
  if self.NodeDB[node.uuid] then
    print("AddNodeToNodeDB Error: existed node!")
    return false
  end
  self.NodeDB[node.uuid] = node
  if node.children then
    for i = 1, #node.children do
      self:AddNodeToNodeDB(node.children[i])
    end
  end
  if node.Decorators then
    for i = 1, #node.Decorators do
      self:AddNodeToNodeDB(node.Decorators[i])
    end
  end
  if node.messages and node.messages.args then
    for i = 1, #node.messages.args do
      self:AddNodeToNodeDB(node.messages.args[i])
    end
  end
  if node.innerOutputer then
    self:AddNodeToNodeDB(node.innerOutputer)
  end
end

function AIProject:SetNodeParent(child, parent, isDecorator, toIndex)
  if not child then
    return false
  end
  if isDecorator then
    child:DecoratorSetParent(parent, toIndex)
  else
    child:SetParent(parent, toIndex)
  end
  if self.topNodeDB[child.uuid] then
    if parent then
      self.topNodeDB[child.uuid] = nil
    end
  elseif not parent then
    self.topNodeDB[child.uuid] = child
  end
  self.rootnode:SetRunSort(self.rootnodeRunSort)
  return true
end

function AIProject:SetNodeParentByUUID(childuuid, parentuuid, index)
  local child = self:FindNodeFast(childuuid)
  local parent = self:FindNodeFast(parentuuid)
  self:SetNodeParent(child, parent, false, index)
end

function AIProject:SetDecoratorParentByUUID(childuuid, parentuuid, index)
  local child = self:FindNodeFast(childuuid)
  local parent = self:FindNodeFast(parentuuid)
  self:SetNodeParent(child, parent, true, index)
end

function AIProject:MoveNodeChild(container, parentuuid, childuuid, toIndex)
  if not (parentuuid and childuuid) or not toIndex then
    return false
  end
  local parent = self:FindNodeFast(parentuuid)
  if not parent then
    return false
  end
  local ret = parent:MoveChild(container, childuuid, toIndex)
  if ret then
    self.rootnode:SetRunSort(self.rootnodeRunSort)
  end
  return ret
end

function AIProject:CanNodeSetParentTo(child, parent)
  if not child then
    return false
  end
  if parent and self:IsRootNode(parent.uuid) and self.rootnode and self.rootnode.children and self.rootnode.children[1] then
    return false
  end
  return true
end

function AIProject:CanNodeSetParentToByUUID(childuuid, parentuuid)
  local child = self:FindNodeFast(childuuid)
  local parent = self:FindNodeFast(parentuuid)
  return self:CanNodeSetParentTo(child, parent)
end

function AIProject:NodeInsertTo(interNodeuuId, outerNodeuuid)
  local interNode = self:FindNodeFast(interNodeuuId)
  if not interNode then
    return false
  end
  local outerNode = self:FindNodeFast(outerNodeuuid)
  if not interNode:SetParent(outerNode) then
    return false
  end
  if self.topNodeDB[interNode.uuid] then
    if outerNode then
      self.topNodeDB[interNode.uuid] = nil
    end
  elseif not outerNode then
    self.topNodeDB[interNode.uuid] = interNode
  end
  return true
end

function AIProject:SetNodePosition(node, x, y)
  if not node then
    return
  end
  node:SetPosition(x, y)
end

function AIProject:GetNodePosition(node)
  if not node then
    return
  end
  return node:GetPosition()
end

function AIProject:IsRootNode(nodeuuid)
  if self.rootnodeUUID == nodeuuid then
    return true
  end
  return false
end

function AIProject:NewNode()
  local param = {}
  local node = ClassList.AINode.new(param)
  local uuid = GetInst("AIUUIDManager"):GenNodeUUID()
  node.uuid = uuid
  return node
end

function AIProject:NewOutputer()
  local param = {}
  local node = ClassList.AIOutputer.new(param)
  local uuid = GetInst("AIUUIDManager"):GenNodeUUID()
  node.uuid = uuid
  return node
end

function AIProject:NewNodeFromCfg(cfg)
  local node
  if GetInst("AINodeInterface"):IsOutputer(cfg.Type) then
    node = self:NewOutputer()
  else
    node = self:NewNode()
  end
  node:InitFromTable(cfg)
  return node
end

function AIProject:CreateRootNode()
  local rootnode = self:NewNode()
  rootnode.uuid = self.rootnodeUUID
  rootnode:SetType(AIDefine.NodeType.Root)
  rootnode.Name = "\230\160\185"
  self.rootnode = rootnode
end

function AIProject:SetBlackBoard(bb)
  self.blackboard = bb
end

function AIProject:FindNode(uuid)
  if not uuid then
    return false
  end
  if self.topNodeDB[uuid] then
    return self.topNodeDB[uuid]
  end
  if self.rootnode.uuid == uuid then
    return self.rootnode
  end
  return self.rootnode:GetPosterity(uuid)
end

function AIProject:FindNodeFast(uuid)
  return self.NodeDB[uuid]
end

function AIProject:GenBlackBoardFileName()
  return self.projectdir .. "/" .. "blackboard.db"
end

function AIProject:NewBlackBoard()
  local param = {}
  local bb = ClassList.AIBlackBoard.new(param)
  local uuid = GetInst("AIUUIDManager"):GenBlackBoardUUID()
  bb.uuid = uuid
  return bb
end

function AIProject:CreateBlackBoard()
  self.blackboard = self:NewBlackBoard()
  self.blackboard:SetOwner(self)
end

function AIProject:LoadBlackBoard()
  local filename = self:GenBlackBoardFileName()
  local luaTable = GetInst("AIFileManager"):UnSerializeFileToTable(filename)
  if not luaTable or not luaTable.uuid then
    return
  end
  local uin = GetInst("AIUUIDManager"):GetUinFromUUID(luaTable.uuid)
  if self:GetClass() and self:GetClass() == AIDefine.ProjectClass.Official then
  elseif not uin or uin ~= self.uin then
    return
  end
  self.blackboard:LoadFromTable(luaTable)
end

function AIProject:SaveBlackBoard()
  local json = GetInst("AIFileManager"):SerializeToJson(self.blackboard)
  if not json or json == "" then
    print("SaveBlackBoard:Failed!")
    return false
  end
  local filename = self:GenBlackBoardFileName()
  GetInst("AIFileManager"):SaveFile(filename, json)
end

function AIProject:CreateVariable(varType, varName, DefaultVal, uuid)
  if not self.blackboard then
    print("")
    return false
  end
  return self.blackboard:CreateVariable(varType, varName, DefaultVal, uuid)
end

function AIProject:DeleteVariable(varType, uuid)
  return self.blackboard:DeleteVariable(varType, uuid)
end

function AIProject:SetVariableInfo(varType, uuid, varName, defaultVal)
  if not self.blackboard then
    print("")
    return false
  end
  return self.blackboard:SetVariableInfo(varType, uuid, varName, defaultVal)
end

function AIProject:GetVariable(varType, uuid)
  if not self.blackboard then
    print("")
    return false
  end
  return self.blackboard:GetVariable(varType, uuid)
end

function AIProject:GetVariableByUUid(uuid)
  if not self.blackboard then
    print("")
    return false
  end
  return self.blackboard:GetVariableByUUid(uuid)
end

function AIProject:CanNewVarlib(varType)
  if not self.blackboard then
    return false
  end
  return self.blackboard:CanNewVarlib(varType)
end

function AIProject:AddGlobalComments(content)
  table.insert(self.commentsArray, content)
end

function AIProject:RemoveGlobalComments(id)
  for index, value in ipairs(self.commentsArray) do
    if value.id == id then
      table.remove(self.commentsArray, index)
      return
    end
  end
end

function AIProject:GetAllComments()
  return self.commentsArray
end

function AIProject:GetOneComments(id)
  for index, value in ipairs(self.commentsArray) do
    if value.id == id then
      return value
    end
  end
end

function AIProject:SetCommentsData(id, data)
  for index, value in ipairs(self.commentsArray) do
    if value.id == id then
      self.commentsArray[index] = data
    end
  end
  print("AIProject:SetCommentsData ERROR", id)
end

function AIProject:SetCreateComments(id, b)
  local data = self:GetOneComments(id)
  if not data then
    print("AIProject:SetCreateComments ERROR", id)
    return
  end
  data.createComments = b
end

function AIProject:GetCreateComments(id)
  local data = self:GetOneComments(id)
  if data then
    return data.createComments
  end
end

function AIProject:SetGlobalComments(id, text)
  local data = self:GetOneComments(id)
  if not text or not data then
    print("AIProject:SetGlobalComments ERROR", id)
    return
  end
  data.text = text
end

function AIProject:GetGlobalComments(id)
  local data = self:GetOneComments(id)
  if not data then
    return
  end
  return data.text
end

function AIProject:SetCommentsPosition(id, x, y)
  local data = self:GetOneComments(id)
  if not data then
    print("AIProject:SetCommentsPosition ERROR", id)
    return
  end
  data.x = x
  data.y = y
end

function AIProject:GetCommentsPosition(id)
  local data = self:GetOneComments(id)
  if not data then
    return
  end
  return {
    x = data.x,
    y = data.y
  }
end

function AIProject:SetCommentsStatus(id, status)
  local data = self:GetOneComments(id)
  if not data then
    print("AIProject:SetCommentsStatus ERROR", id)
    return
  end
  if status == VisualCodeDef.CommentsStatus.packup or status == VisualCodeDef.CommentsStatus.unfold then
    data.status = status
  end
end

function AIProject:GetCommentsStatus(id)
  local data = self:GetOneComments(id)
  if not data then
    return
  end
  return data.status
end

function AIProject:SetCommentsSize(id, width, height)
  local data = self:GetOneComments(id)
  if not data then
    print("AIProject:SetCommentsSize ERROR", id)
    return
  end
  data.width = width
  data.height = height
end

function AIProject:GetCommentsSize(id)
  local data = self:GetOneComments(id)
  if not data then
    return
  end
  return {
    width = data.width,
    height = data.height
  }
end

function AIProject:SetPosition(x, y)
  if not x or not y then
    return
  end
  self.Position.x = x
  self.Position.y = y
end

function AIProject:GetPosition()
  return self.Position
end

function AIProject:SetScale(scale)
  self.Scale = scale
end

function AIProject:GetScale()
  return self.Scale
end

function AIProject:FindVarQuote(paramid, value)
  local qute = {}
  for uuid, node in pairs(self.NodeDB) do
    if node.messages and node.messages.args then
      for j = 1, #node.messages.args do
        local arg = node.messages.args[j]
        if arg.CheckId == paramid then
          if value == arg.Value then
            local arguuid = arg.uuid
            qute[node.ID] = qute[node.ID] or {
              icount = 0,
              info = {}
            }
            qute[node.ID].info[uuid] = qute[node.ID].info[uuid] or {}
            table.insert(qute[node.ID].info[uuid], {
              argid = arguuid,
              argix = j,
              iner = false
            })
            qute[node.ID].icount = qute[node.ID].icount + 1
          elseif arg.innerOutputer and arg.innerOutputer.Value == value then
            local arguuid = arg.innerOutputer.uuid
            qute[node.ID] = qute[node.ID] or {
              icount = 0,
              info = {}
            }
            qute[node.ID].info[uuid] = qute[node.ID].info[uuid] or {}
            table.insert(qute[node.ID].info[uuid], {
              argid = arguuid,
              argix = j,
              iner = true
            })
            qute[node.ID].icount = qute[node.ID].icount + 1
          end
        end
      end
    end
  end
  for uuid, node in pairs(self.topNodeDB) do
    if node.messages and node.messages.args and #node.messages.args == 0 and node.Value == value then
      local arguuid = uuid
      qute[node.ID] = qute[node.ID] or {
        icount = 0,
        info = {}
      }
      qute[node.ID].info[uuid] = qute[node.ID].info[uuid] or {}
      table.insert(qute[node.ID].info[uuid], {
        argid = arguuid,
        argix = 0,
        iner = false
      })
      qute[node.ID].icount = qute[node.ID].icount + 1
    end
  end
  return qute
end

function AIProject:FindCustomArgQuote(referid)
  local qute = {}
  for uuid, node in pairs(self.NodeDB) do
    if node.messages and node.messages.args then
      for j = 1, #node.messages.args do
        local arg = node.messages.args[j]
        if arg.referId then
          if arg.referId == referid then
            local arguuid = arg.uuid
            qute[node.ID] = qute[node.ID] or {
              icount = 0,
              info = {}
            }
            qute[node.ID].info[uuid] = qute[node.ID].info[uuid] or {}
            table.insert(qute[node.ID].info[uuid], {
              argid = arguuid,
              argix = j,
              iner = false
            })
            qute[node.ID].icount = qute[node.ID].icount + 1
          end
        elseif arg.innerOutputer and arg.innerOutputer.referId and arg.innerOutputer.referId == referid then
          local arguuid = arg.innerOutputer.uuid
          qute[node.ID] = qute[node.ID] or {
            icount = 0,
            info = {}
          }
          qute[node.ID].info[uuid] = qute[node.ID].info[uuid] or {}
          table.insert(qute[node.ID].info[uuid], {
            argid = arguuid,
            argix = j,
            iner = true
          })
          qute[node.ID].icount = qute[node.ID].icount + 1
        end
      end
    end
  end
  for uuid, node in pairs(self.topNodeDB) do
    if node.messages and node.messages.args and #node.messages.args == 0 and node.referId == referid then
      local arguuid = uuid
      qute[0] = qute[0] or {
        icount = 0,
        info = {}
      }
      qute[0].info[uuid] = qute[0].info[uuid] or {}
      table.insert(qute[0].info[uuid], {
        argid = arguuid,
        argix = 0,
        iner = false
      })
      qute[0].icount = qute[0].icount + 1
    end
  end
  return qute
end

function AIProject:CheckItemArg()
  local reqmsg = {}
  local qute = {}
  
  local function SecahNode(Nodes)
    for uuid, node in pairs(Nodes) do
      if not qute[node.uuid] then
        if node.BlockType == AIDefine.AIBlockType.MapVar then
          if not GetInst("AIEditorFactory"):GetVarlibDef(node.Value) then
            qute[node.uuid] = 1
          end
        elseif node.CheckId == 1090 then
          local value = node.Value
          if value and value ~= "" and not reqmsg[value] then
            reqmsg[value] = GetInst("VCCustomMsgMgr"):GetMsgById(value)
            if not reqmsg[value] then
              qute[node.uuid] = 2
            end
          end
        elseif node.ID == 100003 or node.ID == 500203 then
          if node.messages and node.messages.args and node.messages.args[1] and node.messages.args[1].Value and node.messages.args[1].Value ~= "" then
            reqmsg[node.messages.args[1].Value] = GetInst("VCCustomMsgMgr"):GetMsgById(node.messages.args[1].Value)
            if not reqmsg[node.messages.args[1].Value] then
              local defcfg = GetInst("AIBlockCfgMgr"):GetBlocDataByID(node.ID)
              if defcfg then
                node.messages.msg = defcfg.messages.msg
                for i = #node.messages.args, 1, -1 do
                  if node.messages.args[i].CheckId == 1090 then
                    node.messages.args[i].Value = ""
                  else
                    table.remove(node.messages.args, i)
                  end
                end
              end
            end
          end
        elseif node.referId then
          local tmp = utils.split(node.referId, "_")
          if tmp[1] == "msg" and not reqmsg[tmp[2]] then
            reqmsg[tmp[2]] = GetInst("VCCustomMsgMgr"):GetMsgById(tmp[2])
            if not reqmsg[tmp[2]] then
              qute[node.uuid] = 1
            end
          end
        end
      end
    end
  end
  
  SecahNode(self.NodeDB)
  SecahNode(self.topNodeDB)
  for uuid, vv in pairs(qute) do
    if vv == 1 then
      self:DeleteNodeByUUID(uuid)
    else
      if self.NodeDB[uuid] then
        self.NodeDB[uuid].Value = ""
      end
      if self.topNodeDB[uuid] then
        self.topNodeDB[uuid].Value = ""
      end
    end
  end
end
