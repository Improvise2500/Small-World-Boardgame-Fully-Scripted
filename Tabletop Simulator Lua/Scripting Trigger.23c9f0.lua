        function onObjectLeaveScriptingZone(zone, leave_object)
            if zone==self then
                leave_object.highlightOn("Blue")
                leave_object.setColorTint("Blue")
            end
        end
        function onObjectEnterScriptingZone(zone, enter_object)
            if zone==self then
                enter_object.highlightOff()
                enter_object.setColorTint("Blue")
            end
        end
        