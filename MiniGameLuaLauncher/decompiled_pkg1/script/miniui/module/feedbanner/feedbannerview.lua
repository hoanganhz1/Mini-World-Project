local FeedBannerView = Class("FeedBannerView")
local instance

function FeedBannerView:GetInst()
  if instance == nil then
    instance = ClassList.FeedBannerView.instance()
  end
  return instance
end

function FeedBannerView:InitView(param)
  self:GetHandleNodes(param)
  self:SetFeedTitle()
end

function FeedBannerView:GetHandleNodes(param)
  self.widgets = {
    root = param.view
  }
  self.widgets.wonderful = self.widgets.root:getChild("wonderful")
  self.widgets.list_banner = self.widgets.root:getChild("list_banner")
end

function FeedBannerView:SetFeedTitle()
  if self.widgets.wonderful then
    self.widgets.wonderful:setText(GetS(1100002))
  end
end

function FeedBannerView:GetNodes()
  return self.widgets
end

function FeedBannerView:ItemRenderer(idx, sender, data)
  if not data then
    return
  end
  local loader = sender:getChild("loader")
  if loader then
    loader:setMaskTexture("miniui/miniworld/img_banner_mask.png")
    GetInst("FeedBannerMgr"):SetUrlTexture(data.display, function(filePath)
      if loader and not tolua.isnull(loader) then
        loader:setURL(filePath)
      end
    end)
  end
  local text = sender:getChild("idx")
  text:setText("")
end

function FeedBannerView:ItemScrollHead(sender, bAni)
  bAni = bAni or false
  local bOnHead = true
  if sender then
    local posX = sender:getScrollPane():getPosX()
    bOnHead = posX == 0
    if not bOnHead then
      sender:getScrollPane():setPosX(0, bAni)
    end
  end
  return bOnHead
end
