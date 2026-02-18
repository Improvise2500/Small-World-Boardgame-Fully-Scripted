function onObjectLeaveContainer(container, leave_object)
    if container==self then
        leave_object.highlightOn("White")
        leave_object.setColorTint("White")        
    end
end