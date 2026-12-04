local ActivityConcertFacePicView = Class("ActivityConcertFacePicView", ClassList.UIBaseView)

function ActivityConcertFacePicView:Create(params)
  local obj = ClassList.ActivityConcertFacePicView.new(params)
  obj:AfterInit()
  return obj
end

function ActivityConcertFacePicView:Init(param)
  self.super:Init(param)
end

function ActivityConcertFacePicView:AfterInit()
  print("=======ActivityConcertFacePicView:Init()=======")
  self.widget = {}
  self.timeDownTick = 0
  self.picLimit = {w = 1061, h = 694}
  self:InitWidgets()
end

function ActivityConcertFacePicView:GetDeepChild(parent, ...)
  if not parent then
    return nil
  end
  local arg = {
    ...
  }
  arg = table.concat(arg)
  return self:GetChild(arg, parent)
end

function ActivityConcertFacePicView:InitWidgets()
  self.widget.closeBtn = self:GetDeepChild(self.root, "CloseBtn")
  self.widget.gotoActivityBtn = self:GetDeepChild(self.root, "GotoActivityBtn")
  self.widget.facePic = self:GetDeepChild(self.root, "FacePic")
end

function ActivityConcertFacePicView:Refresh(cfg)
  return self:RefreshContent(cfg)
end

function ActivityConcertFacePicView:ResetFacePic(url)
  self.widget.facePic:Hide()
  ActivityConcertMgr:DownloadPicWithCallBack(url, function(szfilePath)
    if szfilePath then
      self.widget.facePic:ReleaseTexture(szfilePath)
      self.widget.facePic:SetTexture(szfilePath)
      self.widget.facePic:Show()
      local pic_x = self.widget.facePic:getRelWidth()
      local pic_y = self.widget.facePic:getRelHeight()
      local scx = self.picLimit.w / pic_x
      local scy = self.picLimit.h / pic_y
      if scx < 1 or scy < 1 then
        local sc = math.min(scx, scy)
        self.widget.facePic:SetSize(pic_x * sc, pic_y * sc)
      end
    end
  end)
end

function ActivityConcertFacePicView:ResetGotoBtn(url)
  self.widget.gotoActivityBtn:Hide()
  ActivityConcertMgr:DownloadPicWithCallBack(url, function(szfilePath)
    if szfilePath then
      local normalTu = self:GetDeepChild(self.widget.gotoActivityBtn, "Normal")
      local pushedTu = self:GetDeepChild(self.widget.gotoActivityBtn, "PushedBG")
      if normalTu then
        normalTu:ReleaseTexture(szfilePath)
        normalTu:SetTexture(szfilePath)
        if pushedTu then
          pushedTu:ReleaseTexture(szfilePath)
          pushedTu:SetTexture(szfilePath)
        end
        local pic_x = normalTu:getRelWidth()
        local pic_y = normalTu:getRelHeight()
        self.widget.gotoActivityBtn:SetSize(pic_x, pic_y)
      end
      self.widget.gotoActivityBtn:Show()
    end
  end)
end

function ActivityConcertFacePicView:ResetBtnAnchor(btnObj, pointCfg)
  local supportPoint = {
    TOPLEFT = true,
    TOPRIGHT = true,
    BOTTOMLEFT = true,
    BOTTOMRIGHT = true,
    TOP = true,
    BOTTOM = true,
    LEFT = true,
    RIGHT = true,
    CENTER = true
  }
  if btnObj and "table" == type(pointCfg) and pointCfg.point and pointCfg.relative_point and pointCfg.x and pointCfg.y and supportPoint[string.upper(pointCfg.point)] and supportPoint[string.upper(pointCfg.relative_point)] then
    btnObj:SetPoint(pointCfg.point, self.widget.facePic:GetName(), pointCfg.relative_point, pointCfg.x, pointCfg.y)
  end
end

function ActivityConcertFacePicView:SafeResetBtnAnchor(...)
  pcall(ActivityConcertFacePicView.ResetBtnAnchor, self, ...)
end

function ActivityConcertFacePicView:RefreshContent(cfg)
  if "table" == type(cfg) and cfg.picUrl then
    self:ResetFacePic(cfg.picUrl)
    self:ResetGotoBtn(cfg.gotoImgUrl)
    self:SafeResetBtnAnchor(self.widget.closeBtn, cfg.closeArchor)
    self:SafeResetBtnAnchor(self.widget.gotoActivityBtn, cfg.gotoArchor)
    return true
  end
  return false
end
