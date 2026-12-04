local ListViewTestModel = Class("ListViewTestModel", ClassList.UIBaseModel)

function ListViewTestModel:Create(param)
  return ClassList.ListViewTestModel.new(param)
end

function ListViewTestModel:Init()
  if not self.data then
    self.data = {}
  end
  self:InitData()
end

function ListViewTestModel:InitData()
  self.data = {
    {ID = 1, Name = "test_1"},
    {ID = 2, Name = "test_2"},
    {ID = 3, Name = "test_3"},
    {ID = 4, Name = "test_4"},
    {ID = 5, Name = "test_5"},
    {ID = 6, Name = "test_6"},
    {ID = 7, Name = "test_7"},
    {ID = 8, Name = "test_8"},
    {ID = 9, Name = "test_9"},
    {ID = 10, Name = "test_10"},
    {ID = 11, Name = "test_11"},
    {ID = 12, Name = "test_12"},
    {ID = 13, Name = "test_13"},
    {ID = 14, Name = "test_14"},
    {ID = 15, Name = "test_15"},
    {ID = 16, Name = "test_16"},
    {ID = 17, Name = "test_17"},
    {ID = 18, Name = "test_18"}
  }
end

function ListViewTestModel:GetData()
  return self.data
end
