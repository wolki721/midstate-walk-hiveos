#!/usr/bin/env bash
khs=0
stats=null
mds_stats() {
    local json sensors result
    json=$(curl -fsS --max-time 3 http://127.0.0.1:8546/axe/stats) || return 0
    sensors=$(nvidia-smi --query-gpu=index,temperature.gpu,fan.speed --format=csv,noheader,nounits | jq -Rs 'split("\n") | map(select(length>0) | split(",") | map(tonumber? // 0))') || return 0
    result=$(jq -ce --argjson s "$sensors" '
        .uptime_s as $up | select($up>0 and .miner.connected) |
        [.backends[] | select(.kind=="cuda")] as $g | select(($g|length)>0) |
        [$g[].label | split(" ")[1] | rtrimstr(":") | tonumber] as $ids |
        {hs:[$g[] | (.hashes / $up * 10 | round) / 10], hs_units:"hs",
         temp:[$ids[] as $i | $s[$i][1]],fan:[$ids[] as $i | $s[$i][2]],
         uptime:$up,ar:[.miner.accepted,.miner.rejected],algo:"midstate-walk",ver:"7.1.12"}
    ' <<< "$json") || return 0
    stats=$result
    khs=$(jq -r '.hs|add/1000' <<< "$stats")
}
mds_stats
