----#include stattracker/stats

STAT_URL = ""
ID = false
DEBUG = false

function loadStats(save_state, stat_url, initial_wait, interval, debug)
    STAT_URL = stat_url
    local initial_wait = initial_wait or 600
    local interval = interval or 120
    if debug then DEBUG=debug end

    local state = JSON.decode(save_state)
    if state and state ~= "" then
        if DEBUG then log("Found save state") end
        if state.ID then
            if DEBUG then log("found ID "+state.ID+" in save state") end
            ID = state.ID
        else
            if DEBUG then log("no ID found in save_state. Registering new session") end
        end
    end
    if not ID then
        if DEBUG then log("No ID so setting timer to request new one.") end
        function get_id()
            WebRequest.post(STAT_URL, {moment="start", num_players=#getSeatedPlayers(), delay=initial_wait}, save_id)
        end
        Wait.time(get_id, initial_wait)
        Wait.time(ping, interval, -1)
    else
        if DEBUG then log("Session already started (rewinded?) only setting interval") end
        Wait.time(ping, 60*2, -1)
    end
end

function l(w)
    if DEBUG then log(w.text) end
end

function ping()
    if DEBUG then log("Pinging stats.") end
    WebRequest.post(STAT_URL, {moment="ping", id=ID}, l)
end

function save_id(w)
    if DEBUG then log("Received ID.") end
    if DEBUG then log(w.text) end
    current_save = JSON.decode(self.script_state)
    if not current_save then current_save={} end
    ret = JSON.decode(w.text)
    ID = ret.id
    current_save["ID"] = ID
    self.script_state = JSON.encode(current_save)
end

----#include stattracker/stats

mountain_locations={
    {
        {-13.00, 1.43, 3.42},
        {3.72, 1.43, 3.48},
        {15.72, 1.43, -0.70},
        {4.08, 1.43, -8.42}
    },{
        {-14.76, 1.43, 0.57},
        {-4.96, 1.43, 9.68},
        {-7.92, 1.43, -7.73},
        {-3.16, 1.43, -9.02},
        {1.79, 1.43, 5.54},
        {4.95, 1.43, 0.20},
        {16.19, 1.43, 1.83}
    },{
        {-12.78, 1.43, 0.38},
        {-6.56, 1.43, -10.43},
        {-2.78, 1.43, -2.11},
        {-0.42, 1.43, -6.19},
        {2.42, 1.43, 7.02},
        {11.44, 1.43, 4.84},
        {7.82, 1.43, -8.41},
        {6.28, 1.43, -13.65},
    },{
        {-10.34, 1.43, 14.97},
        {-0.46, 1.43, 15.76},
        {6.93, 1.43, 12.04},
        {3.84, 1.43, 7.73},
        {11.54, 1.43, 3.93},
        {-3.55, 1.43, -0.99},
        {8.79, 1.43, -7.99},
        {6.84, 1.43, -12.74},
        {0.79, 1.43, -14.76}
    },{
        {-16.81, 1.43, 11.36},
        {-1.88, 1.43, 14.80},
        {5.69, 1.43, 14.47},
        {21.85, 1.43, 13.65},
        {-11.38, 1.43, 4.04},
        {18.10, 1.43, 2.20},
        {1.77, 1.43, -0.89},
        {5.12, 1.43, -3.81},
        {10.68, 1.43, -5.45},
        {-22.48, 1.43, -6.78},
        {-7.80, 1.43, -8.79}
    }
}

lost_tribes_locations={
    {
        {-12.99, 1.48, -1.90},
        {-14.25, 1.48, -6.81},
        {-5.77, 1.48, 2.29},
        {-4.44, 1.48, -2.83},
        {-1.60, 1.48, -8.79},
        {3.43, 1.48, -3.08},
        {4.29, 1.48, 7.85},
        {8.90, 1.48, -0.66},
        {15.74, 1.48, 4.21}
    },{
        {-14.49, 1.48, 4.70},
        {-6.18, 1.48, -0.67},
        {-4.89, 1.48, -5.07},
        {-3.04, 1.48, 3.45},
        {4.05, 1.48, -5.32},
        {9.17, 1.48, -7.93},
        {8.78, 1.48, -2.78},
        {7.45, 1.48, 4.66},
        {11.46, 1.48, 7.72},
        {13.49, 1.48, -4.11}
    },{
        {-10.02, 1.48, 7.42},
        {-3.74, 1.48, 9.92},
        {-1.46, 1.48, 13.46},
        {3.61, 1.48, 12.54},
        {6.80, 1.48, 4.02},
        {-6.71, 1.48, 5.62},
        {-4.76, 1.48, 1.90},
        {-13.90, 1.48, -5.84},
        {-7.20, 1.48, -6.49},
        {10.22, 1.48, -3.69},
        {14.06, 1.48, -4.37},
        {-1.60, 1.48, -11.14},
        {1.70, 1.48, -12.29},
        {5.18, 1.48, -6.65}
    },{
        {8.04, 1.48, 14.71},
        {-2.76, 1.48, 10.46},
        {-12.78, 1.48, 5.12},
        {-5.62, 1.48, 6.55},
        {-1.11, 1.48, 6.32},
        {8.90, 1.48, 7.02},
        {-4.50, 1.48, 2.67},
        {-7.49, 1.48, -0.46},
        {8.08, 1.48, -0.07},
        {-6.33, 1.48, -5.91},
        {7.39, 1.48, -4.65},
        {15.32, 1.48, -4.49},
        {-15.00, 1.48, -8.59},
        {-10.35, 1.48, -9.54},
        {-1.14, 1.48, -10.20},
        {13.72, 1.48, -8.65},
        {-14.31, 1.48, -13.95},
        {-9.04, 1.48, -14.19}
    },{
        {-11.67, 1.48, 9.55},
        {-4.41, 1.48, 10.41},
        {4.74, 1.48, 10.06},
        {13.58, 1.48, 12.03},
        {19.94, 1.48, 8.96},
        {-14.63, 1.48, 6.30},
        {-4.71, 1.48, 5.36},
        {9.38, 1.48, 6.00},
        {15.81, 1.48, 6.17},
        {-14.75, 1.48, -0.02},
        {-3.45, 1.48, 1.23},
        {5.33, 1.48, 1.36},
        {15.23, 1.48, -0.50},
        {-19.46, 1.48, -3.19},
        {-12.35, 1.48, -3.30},
        {15.91, 1.48, -4.08},
        {-19.27, 1.48, -10.66},
        {1.43, 1.48, -10.88},
        {7.03, 1.48, -9.12},
        {17.61, 1.48, -9.22},
        {-3.16, 1.48, -13.58}
    }
}


function setup(tab)
    num_players = tab[1]
    function setupCo()
        mountains = getObjectFromGUID("aaaa66")
        lost_tribes = getObjectFromGUID("9fe2f6")
        
        -- MOUNTAINS: Locked immediately
        for _, pos in ipairs(mountain_locations[num_players-1]) do
            mountains.takeObject({
                position = pos,
                callback_function = function(obj) obj.setLock(true) end
            })
            wait(10)
        end

        -- LOST TRIBES: Not locked (Interactable)
        for _, pos in ipairs(lost_tribes_locations[num_players-1]) do
            lost_tribes.takeObject({position=pos})
            wait(10)
        end

        mountains.destruct()
        lost_tribes.destruct()
        return 1
    end
    startLuaCoroutine(self, 'setupCo')
    loadStats(self.script_state, "https://script.google.com/macros/s/AKfycbwTpF4pRngiTTsqaaP6bCn4dS27Vjri4UIL3yZHS4SqDhkN9q4/exec", 300, 120, false)
end

function wait(x)
    for i=1, x do
        coroutine.yield()
    end
end