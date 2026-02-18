        function onObjectLeaveScriptingZone(zone, leave_object)
            if zone==self then
                leave_object.highlightOn("Purple")
                leave_object.setColorTint("Purple")
            end
        end
        function onObjectEnterScriptingZone(zone, enter_object)
            if zone==self then
                enter_object.highlightOff()
                enter_object.setColorTint("Purple")
            end
        end
        