local AIBlockFieldFnParam = ClassEx("AIBlockFieldFnParam", ClassList.AIEditorScriptNode)

function AIBlockFieldFnParam:Init(data)
  self:CreateUI(self.cfg)
end

function AIBlockFieldFnParam:OnExit()
end

function AIBlockFieldFnParam:MergeWith()
  return false
end

function AIBlockFieldFnParam:CreateUI(cfg)
  self.lineWidth = VisualCodeDef.blockUIDef.LINEWIDTH
  self.uiNode = UIPackage:createObject("ugc_visualcode", "functionParam")
  self.bgStroke = self.uiNode:getChild("bgStroke")
  if self._parentUiNode then
    self._parentUiNode:addChild(self.uiNode)
  end
  self.lable = GBasicTextField:create()
  self.lable:setFontSize(20)
  self.lable:setColor({
    r = 255,
    g = 255,
    b = 255
  })
  self.lable:setPivot(0.5, 0.5, true)
  self.uiNode:addChild(self.lable)
  self.bgStroke:setPosition(0, 0)
  if cfg.BlockType == AIDefine.AIBlockType.CusArg then
    self.bgStroke:setIcon("ui://ugc_visualcode/param_var_line")
  elseif cfg.type == VCFieldType.LabelBoolean then
    self.bgStroke:setIcon("ui://ugc_visualcode/param_bool_line")
  end
  local data = GetInst("VisualCodeDataManager"):GetParamInfo(cfg.paramid, cfg.valuetype, cfg.value)
  self.value = cfg.referId and cfg.name or data.desc
  self:SetText(self.value)
  AIBlockFieldFnParam.super.CreateUI(self, cfg)
end

function AIBlockFieldFnParam:SetText(text)
  self.lable:setText(text)
  local size = self.lable:getSize()
  local height = 42
  local width = size.width + 34
  self:SetSize(width, height)
  self.lable:setPosition(width / 2, height / 2)
  self.bgStroke:setSize(width, height)
end

function AIBlockFieldFnParam:SetParentColor(color, strokeColor)
  if color and self.ownerType == VSBlockType.Function then
    self.bgStroke:setColor(color)
  end
end

function AIBlockFieldFnParam:SetOwner(owner)
  self.owner = owner
  if owner and owner.GetBlockType then
    self.ownerType = owner:GetBlockType()
    if self.ownerType == VSBlockType.Function then
      if self.cfg.type == VCFieldType.LabelValue then
        self.bgStroke:setIcon("ui://ugc_visualcode/param_var")
      elseif self.cfg.type == VCFieldType.LabelBoolean then
        self.bgStroke:setIcon("ui://ugc_visualcode/param_bool")
      end
    end
  end
end

function AIBlockFieldFnParam:PickUp()
  local menuType
  if self.owner then
    menuType = self.owner:GetMenuType()
  end
  local cfg
  if self.cfg.name == VCBlockName.EventArg and type(self.cfg.value) == "number" then
    cfg = GetInst("VCBlockCfgMgr"):GetBlocDataByID(self.cfg.value)
  end
  if cfg == nil then
    cfg = self:FunctionArgCfgToBlockCfg(self.cfg, self.value, menuType)
  end
  local luaNode = GetInst("AIEditorFactory"):AddNode({defCfg = cfg})
  luaNode:SetDefCfg(cfg)
  return luaNode
end

function AIBlockFieldFnParam:FunctionArgCfgToBlockCfg(argcfg, strMsg, Type)
  local blockcfg = {}
  if argcfg.BlockType == AIDefine.AIBlockType.CusArg then
    blockcfg.BlockType = AIDefine.AIBlockType.Value
    blockcfg.InputType = AIDefine.InputType.Undefine
    blockcfg.name = argcfg.name
    blockcfg.referId = argcfg.referId
    blockcfg.value = argcfg.value
    blockcfg.CheckId = argcfg.paramid
    if argcfg.paramid == 1005 then
      blockcfg.output = 6
    elseif argcfg.paramid == 1010 then
      blockcfg.output = 11
    end
    blockcfg.Type = AIDefine.NodeType.Outputer
    blockcfg.LeftOrRight = 1
    blockcfg.leftorright = blockcfg.LeftOrRight
  end
  blockcfg.messages = {
    msg = strMsg,
    args = {}
  }
  return blockcfg
end
