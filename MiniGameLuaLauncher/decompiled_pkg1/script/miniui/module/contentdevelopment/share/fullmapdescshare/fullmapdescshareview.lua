local FullMapDescShareView = Class("FullMapDescShareView", ClassList.UIBaseView)

function FullMapDescShareView:Create(param)
  return ClassList.FullMapDescShareView.new(param)
end

function FullMapDescShareView:Init(param)
end

function FullMapDescShareView:InitView(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.root:SetFrameStrata(FS_HIGH)
  self.root:SetFrameLevel(3201)
  if not check_apiid_ver_conditions(ns_version.qq_share.show_QR_code) then
    self.widgets.qrc:setVisible(false)
    self.widgets.qrcLabel:setVisible(false)
  end
  self.widgets.authorId:setText(GetS(3070) .. ":" .. param.authorid)
  self.widgets.author:setText(GenerateUBBStr(DefMgr:filterString(param.author)))
  if not param.map then
    if param.bInGame then
      HeadCtrl:DefaultHeadTex(self.widgets.ico)
      local head_frame_id_ = getkv("head_frame_id")
      if head_frame_id_ and 0 < head_frame_id_ then
        self.widgets.icoFrame:setIcon(HeadFrameCtrl:getTexPath(head_frame_id_))
      end
    end
    local worldDesc = AccountManager:findWorldDesc(CurWorld:getOWID())
    if worldDesc then
      self.widgets.map:setText(worldDesc.realNickName .. GetS(59))
      self.widgets.mapIco:setIcon("ui://share/image/img_invitationcard")
      self.root:getChildByPath("n52.n82.m2_title1"):setVisible(false)
      self.root:getChildByPath("n52.n82.m2_title2"):setVisible(false)
      self.root:getChildByPath("n52.n82.m2_title3"):setVisible(true)
      self.widgets.like:setVisible(false)
    end
  else
    self.root:getChildByPath("n52.n82.m2_title3"):setVisible(false)
    MapDescShareSetIcoAndFrame(self.widgets.ico, self.widgets.icoFrame, param.map)
    self.widgets.map:setText(param.map.name)
    local pic_name = param.map.download_thumb_md5 .. ".png_"
    if type(param.map.download_thumb_url) == "string" and #param.map.download_thumb_url >= 10 then
      pic_name = ns_advert.func.trimUrlFile(param.map.download_thumb_url) .. "_"
    end
    local imgPath
    if pic_name == "" or pic_name == ".png_" then
      imgPath = "ui/snap_empty.png"
    else
      imgPath = mapservice.downloadThumbnailRoot .. pic_name
    end
    self.widgets.mapIco:setIcon(imgPath)
    local download_num = param.map.download_count or 0
    local StrDownNum = ""
    if lang_show_as_K() and 1000 < download_num then
      StrDownNum = string.format("%0.1f", download_num / 1000) .. "k"
    elseif 10000 < download_num then
      StrDownNum = string.format("%0.1f", download_num / 10000) .. GetS(3841)
    else
      StrDownNum = tostring(download_num)
    end
    local type = GetDescShareType(download_num)
    self.widgets.style:setSelectedIndex(type)
    if 0 == type then
      self.widgets.likeLeft:setText(GetS(1000184))
      self.widgets.like:setVisible(false)
      self.widgets.likeRight:setVisible(false)
    elseif 1 == type then
      self.widgets.down:setVisible(false)
      self.widgets.shareLeft:setText(GetS(1000184))
      self.widgets.shareLeft:setWidth(300)
      self.widgets.shareRight:setVisible(false)
    end
  end
  if param.wholeCreateParam then
    local tipTitle = self.root:getChildByPath("n52.n82.m2_title3")
    tipTitle:setVisible(true)
    self.widgets.likeLeft:setVisible(false)
    t_share_data.text = param.wholeCreateParam.bottomDesc
    t_share_data.title = param.wholeCreateParam.title
    tipTitle:setText(param.wholeCreateParam.title)
  end
end

return FullMapDescShareView
