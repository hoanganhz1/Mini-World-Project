local DecoratorUtils = {}
_G.DecoratorUtils = DecoratorUtils

function DecoratorUtils:decorate(class, clsInnerDecorator)
  class.m_clsInnerDecorator = clsInnerDecorator
end

function DecoratorUtils:unwrap(class)
  if not class then
    return nil
  end
  local clsInnerDecorator = class.m_clsInnerDecorator
  class.m_clsInnerDecorator = nil
  class:recycle()
  return clsInnerDecorator
end

function DecoratorUtils:recycleAll(class)
  while class do
    class = self:unwrap(class)
  end
  return nil
end

function DecoratorUtils:hasInner(class)
  return class ~= nil and class.m_clsInnerDecorator ~= nil
end
