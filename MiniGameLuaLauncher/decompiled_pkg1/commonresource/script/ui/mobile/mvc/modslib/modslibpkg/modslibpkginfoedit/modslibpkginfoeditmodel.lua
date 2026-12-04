local ModsLibPkgInfoEditModel = Class("ModsLibPkgInfoEditModel", ClassList.UIBaseModel)

function ModsLibPkgInfoEditModel:Create(param)
  return ClassList.ModsLibPkgInfoEditModel.new(param)
end

function ModsLibPkgInfoEditModel:Init()
  self.data.modEditData = {}
end

function ModsLibPkgInfoEditModel:InitCreatPkgInfo()
  self.data.modEditData.creat = {
    nowVersion = GetClientInfo():GetClientVersion(),
    author = "",
    name = "",
    description = "",
    snapshotPath = "ui/mobile/texture0/bigtex/cjk_tydt02.png",
    openedit = true
  }
  if WorldMgr and WorldMgr.getPlayerByUin then
    local player = WorldMgr:getPlayerByUin(self.define.uin)
    if player then
      self.data.modEditData.creat.author = player:getNickname()
    end
  else
    self.data.modEditData.creat.author = ""
  end
  return self.data.modEditData.creat
end

function ModsLibPkgInfoEditModel:SetModEditData(pkgDesc)
  self.data.enterType = self:GetIncomingParam().enterType
  if self.data.enterType == self.define.enterType.creat then
    self.data.modEditData.creat = pkgDesc
  elseif self.data.enterType == self.define.enterType.edit then
    self.data.modEditData.edit = pkgDesc
  end
end

function ModsLibPkgInfoEditModel:GetModEditData()
  self.data.enterType = self:GetIncomingParam().enterType
  if self.data.enterType == self.define.enterType.creat then
    return self.data.modEditData.creat
  elseif self.data.enterType == self.define.enterType.edit then
    return self.data.modEditData.edit
  end
end

function ModsLibPkgInfoEditModel:GetModEditOpenEdit()
  if self.data.enterType == self.define.enterType.creat then
    return self.data.modEditData.creat.openedit
  elseif self.data.enterType == self.define.enterType.edit then
    return self.data.modEditData.edit.openedit
  end
end

function ModsLibPkgInfoEditModel:SetModEditOpenEdit(openedit)
  if self.data.enterType == self.define.enterType.creat then
    self.data.modEditData.creat.openedit = openedit
  elseif self.data.enterType == self.define.enterType.edit then
    self.data.modEditData.edit.openedit = openedit
  end
end

function ModsLibPkgInfoEditModel:GetCommentList()
  return self.data.modEditData.commentList
end

function ModsLibPkgInfoEditModel:SetCommentList(commentList)
  self.data.modEditData.commentList = commentList
end

function ModsLibPkgInfoEditModel:GetPicPath()
  if self.data.enterType == self.define.enterType.creat then
    return self.data.modEditData.creat.snapshotPath
  elseif self.data.enterType == self.define.enterType.edit then
    return self.data.modEditData.edit.rootDir
  end
end

function ModsLibPkgInfoEditModel:SetName(text)
  if self.data.enterType == self.define.enterType.creat then
    self.data.modEditData.creat.name = text
  elseif self.data.enterType == self.define.enterType.edit then
    self.data.modEditData.edit.name = text
  end
end

function ModsLibPkgInfoEditModel:SetDesc(text)
  if self.data.enterType == self.define.enterType.creat then
    self.data.modEditData.creat.description = text
  elseif self.data.enterType == self.define.enterType.edit then
    self.data.modEditData.edit.description = text
  end
end

function ModsLibPkgInfoEditModel:SetPicMd5(picMd5)
  if self.data.enterType == self.define.enterType.creat then
    self.data.modEditData.creat.picMd5 = picMd5
  elseif self.data.enterType == self.define.enterType.edit then
    self.data.modEditData.edit.picMd5 = picMd5
  end
end

function ModsLibPkgInfoEditModel:SetSnapshotPath(snapshotPath)
  self.data.modEditData.creat.snapshotPath = snapshotPath
end
