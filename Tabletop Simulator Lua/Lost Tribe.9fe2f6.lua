function onObjectLeaveContainer(container, leave_object)
    if container==self then
        leave_object.highlightOn("Teal")
        leave_object.setColorTint("Teal")        
    end
end