function addVectors(...vectors) {
    const r = [0, 0, 0];
    for (let i = 0; i < 3; i++) {
        r[i] = vectors.reduce((v, vec) => v + (i in vec ? vec[i] : 0), 0);
    }
    return r;
}
function multVector(vector, s) {
    const r = [0, 0, 0];
    for (let i = 0; i < 3; i++) {
        if (i in vector) {
            r[i] = vector[i] * s;
        }
    }
    return r;
}
function lengthVector(vector) {
    return Math.sqrt([0, 1, 2].reduce((sum, i) => sum + (i in vector ? vector[i] : 0), 0));
}
function normalizeAngle(a, minAngle = -180, maxAngle = 180) {
    while (a < minAngle) {
        a += 360;
    }
    while (a > maxAngle) {
        a -= 360;
    }
    return a;
}
function getAngleDistance(a1, a2) {
    const diff = Math.abs(a1 - a2);
    let r = 0;
    if (a1 <= a2) {
        if (diff > 180) {
            r = -(360 - diff);
        } else {
            r = diff;
        }
    } else {
        if (diff > 180) {
            r = 360 - diff;
        } else {
            r = -diff;
        }
    }
    if (Math.abs(r) > 180) {
        $.Msg(`Error\t${a1.toFixed().padStart(3)}\t${a2.toFixed().padStart(3)}\t${r.toFixed().padStart(3)}`)
    }
    return r;
}

function lerp(a, b, t) {
    return a + (b - a) * t;
}

function FindTargetInPosition(position, ignore_self)
{
	var mouseEntities = GameUI.FindScreenEntities( position );
    var localHeroIndex = Players.GetPlayerHeroEntityIndex( Players.GetLocalPlayer() );
    mouseEntities = mouseEntities.filter( function(e) { return e.entityIndex !== localHeroIndex; } );
	for ( var e of mouseEntities )
	{
		if ( !e.accurateCollision )
			continue;
		return e.entityIndex;
	}
	return null;
}

function SetHoverStats(panel, item_name)
{
    panel.SetPanelEvent("onmouseover", () => 
    {
        $.DispatchEvent(
            "UIShowCustomLayoutParametersTooltip",
            panel,
            "shop_tooltip",
            "file://{resources}/layout/custom_game/shop_tooltip/shop_tooltip.xml",
            "item_name=" + item_name
        );
    });
    panel.SetPanelEvent("onmouseout", () => 
    {
        $.DispatchEvent("UIHideCustomLayoutTooltip", panel, "shop_tooltip");
    });
}