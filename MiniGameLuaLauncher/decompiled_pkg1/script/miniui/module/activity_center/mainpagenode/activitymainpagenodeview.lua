local activityMainPageNodeView = Class("activityMainPageNodeView")

function activityMainPageNodeView:GetViewItem(root)
  self.root = root
end

function activityMainPageNodeView:HideView()
  if self.root then
    self.root:setVisible(false)
  end
end

function activityMainPageNodeView:ShowView()
  if self.root then
    self.root:setVisible(true)
  end
end
