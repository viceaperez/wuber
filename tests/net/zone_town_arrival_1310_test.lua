-- #1310: a ride booked to a zone arrives when the accepted summon lands in that zone's town.
local T = ...
local test, eq, ok = T.test, T.eq, T.ok

local function ride(dest, spot, accepted)
	local w = T.newWorld()
	local a = T.driver(w, T.ANITA, { spot = spot, price = 5000, lockEngine = true })
	T.netOnly(a)
	local r = T.rider(w, T.ANA, { spot = "Orgrimmar" })
	T.goOnline(a)
	T.settle(w, 2)
	T.requestVia(r, a.player.name)
	a.W.AcceptRequest(r.W.ride.id)
	w:advance(0.2)
	w:group(a, r)
	a.W.SendStage(r.W.ride.id, "summoning")
	w:advance(0.2)
	r.W.ride.dest, r.W.ride.summonAccepted = dest, accepted
	w:placePlayer(r.player, spot)
	r.W.CheckArrival()
	return r.W.ride.state
end

test("#1310 a ride to a zone arrives in its town once the summon was accepted", function()
	eq(ride("Tanaris", "Gadgetzan", true), "arrived")
end)
test("#1310 the town itself still arrives", function()
	eq(ride("Gadgetzan", "Gadgetzan", true), "arrived")
end)
test("#1310 without an accepted summon the zone's town is no arrival", function()
	ok(ride("Tanaris", "Gadgetzan", nil) ~= "arrived")
end)
test("#1310 another zone's town is no arrival", function()
	ok(ride("Winterspring", "Gadgetzan", true) ~= "arrived")
end)
