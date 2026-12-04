local CreateServer_ArchiveView = Class("CreateServer_ArchiveView", ClassList.UIBaseView)

function CreateServer_ArchiveView:Create(param)
  return ClassList.CreateServer_ArchiveView.new(param)
end

function CreateServer_ArchiveView:Init(param)
  self.super:Init(param)
end

function CreateServer_ArchiveView:InitView()
  self.widgets.archivecount = self.root:getChildByPath("archivecount_text")
  self.widgets.opframe = self.root:getChild("operateframe")
  self:HideOperateFrame()
  self.widgets.progress = {}
end

function CreateServer_ArchiveView:ShowArchiveCount(count)
  self.widgets.archivecount:setText(GetS(55346, count))
  self.widgets.archivelist:setNumItems(count)
end

function CreateServer_ArchiveView:ShowArchiveListData(obj, data, idx)
  if data == nil then
    return
  end
  if tolua.isnull(obj) then
    return
  end
  local name = obj:getChild("name")
  local map = obj:getChild("map")
  local maptype = obj:getChild("type")
  local createTimeText = obj:getChild("lasttimeText")
  local createTime = obj:getChild("lasttime")
  local size = obj:getChild("size")
  local opcontr = obj:getController(self.define.op_control)
  local progress = obj:getChild("progress")
  self.widgets.progress[idx] = progress
  if idx == 1 then
    opcontr:setSelectedIndex(0)
  else
    opcontr:setSelectedIndex(1)
  end
  progress:setVisible(false)
  name:setText(data.room_name)
  maptype:setText(GetInst("MapKindMgr"):GetKindName(data.label))
  size:setVisible(false)
  local time = os.date("%Y-%m-%d %H:%M:%S", data.create_time)
  if data.isUse then
    createTimeText:setText(GetS(9645))
    createTimeText:setColor({
      r = 1,
      g = 194,
      b = 16
    })
    createTime:setVisible(false)
  else
    createTimeText:setText(GetS(55343))
    createTimeText:setColor({
      r = 112,
      g = 111,
      b = 111
    })
    createTime:setVisible(true)
    createTime:setText(time)
  end
  map:setURL("ui/snap_empty.png")
  if data.thumbnail and type(data.thumbnail) == "string" then
    GetInst("GameHallToolInterface"):DownloadPng(map, data.thumbnail)
  end
end

function CreateServer_ArchiveView:ShowOperateFrame(btn, param)
  if tolua.isnull(btn) then
    return
  end
  self.widgets.opframe:setVisible(true)
  self.widgets.btn_mask:setVisible(true)
  local operate_width = self.widgets.opframe:getWidth()
  local operate_height = self.widgets.opframe:getHeight()
  local btn_worldpos = btn:localToGlobal({0, 0})
  local parent_worldpos = self.root:getParent():localToGlobal({0, 0})
  local x = btn_worldpos.x - (parent_worldpos.x + operate_width)
  local y = btn_worldpos.y - (parent_worldpos.y + 10)
  local pos_y = param.pos_y or 0
  if pos_y < btn_worldpos.y + operate_height then
    y = pos_y - operate_height - (parent_worldpos.y + 10)
  end
  self.widgets.opframe:setPosition(x, y)
end

function CreateServer_ArchiveView:HideOperateFrame()
  self.widgets.opframe:setVisible(false)
  self.widgets.btn_mask:setVisible(false)
end

function CreateServer_ArchiveView:GetProgress(index)
  return self.widgets.progress[index]
end

function CreateServer_ArchiveView:SetProgressText(state, progress, index)
  if state == true then
    self.widgets.progress[index]:setVisible(true)
    progress = string.format("%0.2f", progress * 100)
    local progress_text = string.format(GetS(508) .. "%s%%", progress)
    self.widgets.progress[index]:setText(progress_text)
  else
    self.widgets.progress[index]:setVisible(false)
  end
end
