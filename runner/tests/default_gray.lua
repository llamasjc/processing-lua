-- without background() a window starts in Processing's light gray, 204
-- stdout: 100 204 204 204
-- stdout: 300 204 204 204
print(width .. " " .. table.concat({ get(5, 5) }, " "))
function setup() size(300, 200) print(width .. " " .. table.concat({ get(290, 190) }, " ")) exit() end
