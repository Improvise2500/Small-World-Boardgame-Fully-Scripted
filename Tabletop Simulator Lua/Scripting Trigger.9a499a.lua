        function onObjectLeaveScriptingZone(zone, leave_object)
            if zone==self then
                leave_object.highlightOn("Yellow")
                leave_object.setColorTint("Yellow")
            end
        end
        function onObjectEnterScriptingZone(zone, enter_object)
            if zone==self then
                enter_object.highlightOff()
                enter_object.setColorTint("Yellow")
            end
        end
        