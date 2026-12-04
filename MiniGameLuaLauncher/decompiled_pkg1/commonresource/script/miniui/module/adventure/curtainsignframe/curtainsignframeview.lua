local curtainSignFrameView = ClassEx("curtainSignFrameView", ClassList.UIBaseView)

function curtainSignFrameView:Create(param)
  return ClassList.curtainSignFrameView.new(param)
end

function curtainSignFrameView:Init(param)
  self.super:Init(param)
end

function curtainSignFrameView:InitView()
  ClientCurGame:setOperateUI(true)
  m_bIsNeedCloseSignContainer = true
  if OpenContainer then
    local text = OpenContainer:getText()
    if text and 0 < #text then
      local lang_now = get_game_lang()
      local showText = SignManagerGetInstance():parseTextFromLanguageJson(text, lang_now)
      local boardMsgPos = OpenContainer.m_BlockPos
      local boardMsgObjId = OpenContainer.m_ObjId
      local transBoardMsg = TranslateMgr:getMsgBoardTranslate(boardMsgPos.x, boardMsgPos.y, boardMsgPos.z, boardMsgObjId, showText)
      if transBoardMsg then
        self.widgets.curtainFrameText_sign:setText(transBoardMsg)
      else
        self.widgets.curtainFrameText_sign:setText(showText)
      end
    else
      self.widgets.curtainFrameText_sign:setText("")
      self.widgets.curtainFrameText_bkg:setVisible(true)
      self.widgets.curtainFrameText_bkg:setText(GetS(10647))
    end
    local titleName = GetS(21686)
    local blockId = OpenContainer:getAttrib(0)
    local customTitleSigns = {
      1821,
      1830,
      1840,
      1849,
      1856,
      1871,
      1882,
      BLOCK_SIGNS_ARROW,
      BLOCK_SIGNS_ARROW_HANG
    }
    for _, s_signId in ipairs(customTitleSigns) do
      if blockId == s_signId then
        local itemdef = DefMgr:getItemDef(blockId)
        if itemdef then
          titleName = itemdef.Name
        end
        break
      end
    end
    self.widgets.curtainFrameText_title:setText(titleName)
    self.widgets.curtainFrameBtn_save_text:setText(GetS(3934))
  end
end
