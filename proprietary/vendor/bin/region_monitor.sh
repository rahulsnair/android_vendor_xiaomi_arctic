#!/vendor/bin/sh
LOGTAG="region-monitor"
#########  非洲地区  ############
# 摩洛哥 MA
# 埃及 EG
# 南非 ZA
# 科特迪瓦 CI
# 肯尼亚 KE
# 安哥拉 AO
# 突尼斯 TN
# 尼日利亚 NG
# 阿尔及利亚 DZ
# 博茨瓦纳 BW
# 加纳 GH
# 利比亚 LY
# 莫桑比克 MZ
# 索马里 SO
# 坦桑尼亚 TZ
# 乌干达 UG
# 赞比亚 ZM
#########  非洲地区  ############
AF_REGION="MA EG ZA CI KE AO TN NG DZ BW GH LY MZ SO TZ UG ZM"

# 判断是否在非洲区域
is_africa_region() {
    for region in $AF_REGION; do
        if [ "$1" = "$region" ]; then
            return 0
        fi
    done
    return 1
}

# 判断tuing参数是否非洲参数
check_tuning_africa() {
    # 从系统属性获取值
    getprop persist.vendor.cam.sensor.tuning.list | grep -qi "africa"
	local result=$?
	log -t $LOGTAG "result=$result"
    # 判断是否包含 africa（忽略大小写）
    if [ $result -eq 0 ] ;then
        log -t $LOGTAG "curret tuning param is africa"
        return 0
    else
        log -t $LOGTAG "curret tuning param is not africa"
        return 1
    fi
}

MIUI_REGION=$(getprop ro.miui.region)
TUNING_PARAMS=$(getprop persist.vendor.cam.sensor.tuning.list)

log -t $LOGTAG "starting, current miui region=$MIUI_REGION, current tuningparams=$TUNING_PARAMS"


if is_africa_region "$MIUI_REGION"; then
	log -t $LOGTAG "is_africa_region return true"
	check_tuning_africa
	#getprop persist.vendor.cam.sensor.tuning.list | grep -qi "africa"
	STATUS=$?
	log -t $LOGTAG "STATUS=$STATUS"
	if [ $STATUS -ne 0 ]; then
		log -t $LOGTAG "switch tuning params to africa，setprop vendor.cam.trigger af_tuning"
		setprop vendor.cam.trigger af_tuning
	fi
else
	log -t $LOGTAG "is_africa_region return false"
	check_tuning_africa
	#getprop persist.vendor.cam.sensor.tuning.list | grep -qi "africa"
	STATUS=$?
	log -t $LOGTAG "STATUS=$STATUS"
	if [ $STATUS -eq 0 ]; then
		log -t $LOGTAG "switch tuning params to normal，setprop vendor.cam.trigger default"
		setprop vendor.cam.trigger default
	fi
fi

log -t $LOGTAG "region_monitor.sh finished"

exit 0

