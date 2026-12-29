#!/bin/sh
# add user-defined startup scripts here
# reg

# $1: multiclient_enhance para 3:tp 6:delay
# $2: others 1:wifi5 2:1user
# 停止一些应用
sendcmd -pc restart 0;sendcmd 1 -l 0
killall osgid;killall bndmange;killall -9 java
# killall voip;slctool lock 0 0
POTS=`grep 'pots' /proc/capability/portinfo | sed -e 's/pots *: *//g'`
i=0
while [ $i -lt $POTS ]
do
    slctool lock $i 0
    i=`expr $i + 1`
done

# sleep 5

echo 0 5 0 > /proc/tdm
killall ossagentproc
killall dnsmasq
killall mqttd
killall smbd
killall nmbd
killall upnpd
killall buservice
killall mf_mqtt
killall FTTRSpd
killall svcabi
killall ubusd
killall -9 ubus-server
killall multiapd
killall faultprocd
killall ipv6protocol
killall segspdagent
killall iperf3
# kill -9 `ps | grep start.sh | grep -v grep |awk '{print $1}'`
# kill -9 `ps | grep pluginDaemon | grep -v grep |awk '{print $1}'`
# kill -9 `ps | grep managePlugin | grep -v grep |awk '{print $1}'`
killall -9 start.sh
killall -9 pluginDaemon
killall -9 managePlugin
killall -9 vasdocker_monitor.sh
killall -9 vasdocker
killall -9 dpiPlugin
rmmod usb_led
rmmod xdpi

# 老化时间
brctl setageing br0 43200
switchtst -sagetime 43200
echo 43200 > /proc/sys/net/ipv4/neigh/br0/base_reachable_time
echo 43200 > /proc/sys/net/ipv4/neigh/default/base_reachable_time
echo 32 >/proc/net/fastforward/ffe_hash
iwpriv wlan0 set IdleTimeout=43200
iwpriv wlan4 set IdleTimeout=43200

echo "123" > /var/wt.sh
chmod +x /var/wt.sh

# idm中断绑定cpu1
IDMIRQ=`grep 'idm' /proc/interrupts | cut -c 2-3`
# echo 2 > /proc/irq/$IDMIRQ/smp_affinity

CPUNR=`grep 'processor' /proc/cpuinfo | wc -l`

# cpu 1200M
CPU=`grep 'cpuname' /proc/capability/boardtype | sed -e 's/cpuname *: *//g'`
if [ "$CPU" == "ZX279128S" ]; then
    echo 2 > /proc/irq/$IDMIRQ/smp_affinity
    echo "echo gephy_flag=0 > /proc/tm/shell &" > /var/t.sh
    echo "echo -f core_clk_change_128s 4b0,3,2 > /proc/tm/shell &" > /var/wt.sh;/var/wt.sh
    echo "echo -f l2c310_enable_prefetch > /proc/tm/shell &" > /var/wt.sh;/var/wt.sh
    devmem2 0x9410009c w 0xF00
    # cancel idm ratelimit
    fpga -w d5000 3c7
    # 拷机挂死，挂在pcie读寄存器接口readl_relaxed中，增加地址过滤，降低挂死概率
    if [ $2 == "1" ]; then
        echo 1 > /proc/irq/$IDMIRQ/smp_affinity
        echo "echo wifi_txsmp=0 /proc/tm/shell &" > /var/wt.sh;/var/wt.sh
    else
        devmem2 0x800040 w 0x40000000
        devmem2 0x800044 w 0x7fffffff
        devmem2 0x800000 w 0x23
        # off cache prefetch
        devmem2 0xc00f60 w 0x70000000
        echo "echo idm_acp_cfg=1 >/proc/tm/shell &" > /var/wt.sh;/var/wt.sh
        echo "echo idmMode=1 >/proc/tm/shell &" > /var/wt.sh;/var/wt.sh
        echo "echo idmSkbLen=640 >/proc/tm/shell &" > /var/wt.sh;/var/wt.sh
        echo "echo idmSkbRecycleLen=640 >/proc/tm/shell &" > /var/wt.sh;/var/wt.sh
        echo 384 64 4096 > /sys/devices/platform/tm/tmRed/sredoutquecfg
        fpga -w 72007 8888
        #echo 2 >/proc/net/NetfilterPower;cat /proc/net/fastforward/ffe_paras;echo 32 >/proc/net/fastforward/ffe_hash
        fpga -r d3000 1
        # up tcont 1/2
        fpga -w d3000 fa1770
        echo 24 128 6143 > /sys/devices/platform/tm/tmRed/sredoutquecfg
        echo 32 128 6143 > /sys/devices/platform/tm/tmRed/sredoutquecfg
    fi
fi

if [ "$CPU" == "ZX279131" ]; then
    echo 2 > /proc/irq/$IDMIRQ/smp_affinity
    echo "echo -f core_clk_change_131 4b0 > /proc/tm/shell &" > /var/wt.sh;/var/wt.sh
    #echo 2 >/proc/net/NetfilterPower;cat /proc/net/fastforward/ffe_paras;echo 32 >/proc/net/fastforward/ffe_hash
    echo 9 0 3000 > /sys/devices/platform/tm/swSqmg/ssqmgqueueoutramcfg
    echo "echo idmMode=1 >/proc/tm/shell &" > /var/wt.sh;/var/wt.sh
    echo "echo idmSkbLen=640 >/proc/tm/shell &" > /var/wt.sh;/var/wt.sh
    echo "echo idmSkbRecycleLen=640 >/proc/tm/shell &" > /var/wt.sh;/var/wt.sh
    fpga -w 2 2006 40;fpga -w 2 2007 8888
fi

if [ "$CPU" == "ZX279132" ]; then
    if [ "$CPUNR" == "4" ]; then
        echo 4 > /proc/irq/$IDMIRQ/smp_affinity
        WIFI0=`grep 'PCIe PME, aerdrv, 0000' /proc/interrupts | cut -c 2-3`
        #echo 4 > /proc/irq/$WIFI0/smp_affinity
    else
        WIFI0=`grep 'PCIe PME, aerdrv, 0001' /proc/interrupts | cut -c 2-3`
        #echo 2 > /proc/irq/$WIFI0/smp_affinity
    fi
    insmod /kmodule/shellproc.ko
    iwpriv wlan4 mac 180242f0=c0ffc0ff
    iwpriv wlan4 mac 180282f0=b01bb01b
    echo "echo wifi_tx_qlen=16800 >/proc/tm/shell &" > /var/wt.sh;/var/wt.sh
    # up tcont 1/2
    fpga -w 2 801d 3000
    echo tcont1 0 64 12000 > /sys/devices/platform/np/red_debug/uni_queue_set_outside
    echo tcont2 0 64 12000 > /sys/devices/platform/np/red_debug/uni_queue_set_outside
fi

if [ "$CPU" == "ZX279132C" ]; then
    WIFI0=`grep 'PCIe PME, aerdrv, 0002' /proc/interrupts | cut -c 2-3`
    #echo 2 > /proc/irq/$WIFI0/smp_affinity
    insmod /kmodule/shellproc.ko
    iwpriv wlan4 mac 180242f0=c0ffc0ff
    iwpriv wlan4 mac 180282f0=b01bb01b
    echo "echo wifi_tx_qlen=16800 >/proc/tm/shell &" > /var/wt.sh;/var/wt.sh
    # up tcont 1/2
    fpga -w 2 801d 3000
    echo tcont1 0 64 12000 > /sys/devices/platform/np/red_debug/uni_queue_set_outside
    echo tcont2 0 64 12000 > /sys/devices/platform/np/red_debug/uni_queue_set_outside
fi

if [ "$CPU" == "ZX279133" ]; then
    insmod /kmodule/shellproc.ko
    iwpriv wlan4 mac 180242f0=c0ffc0ff
    iwpriv wlan4 mac 180282f0=b01bb01b
    # cpu 1300
    echo 1 > /sys/devices/system/cpu/cpufreq/boost
    echo 1300000 > /sys/devices/system/cpu/cpu0/cpufreq/scaling_setspeed
    cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq
    # up tcont 1/2
    fpga -w 2 801d 3000
    echo tcont1 0 64 12000 > /sys/devices/platform/np/red_debug/uni_queue_set_outside
    echo tcont2 0 64 12000 > /sys/devices/platform/np/red_debug/uni_queue_set_outside
fi

#other deal
echo 1 > /proc/sys/vm/drop_caches
# don't send arp detect pkts
echo 0 > /proc/net/netinfo/fast_offline
# echo watchdog=disable > /proc/watchdog/ctrl

#wifi multiclient special deal
module=`lsmod|awk -F " " '{print $1}'|grep mt`
for m in $module
do
    if [ $m == "mt7916" ]; then
        if [ $1 == "2" ]; then
            echo "echo wifi_tx_qlen=10000 >/proc/tm/shell &" > /var/wt.sh;/var/wt.sh
        fi
        iwpriv wlan4 set ThermalDbgCmd=1:0
        iwpriv wlan4 set veriwaveEn=0
        iwpriv wlan4 set multiclient_enhance=$1
        iwpriv wlan4 set MaxStaNum=60
        iwpriv wlan0 set tempraproenable=0
        iwpriv wlan4 set tempraproenable=0
        iwpriv wlan4 set rxnoreorder=1
        iwpriv wlan4 set rxsmp=1-1-512
        echo "echo wifi_onesta=1 >/proc/tm/shell &" > /var/wt.sh;/var/wt.sh
        if [ $2 == "2" ]; then
            echo "echo wifi_onesta=0 >/proc/tm/shell &" > /var/wt.sh;/var/wt.sh
        fi
        # 适配处理
        # bit0:固定速率
        # bit1:RTS一直重传
        # bit2:时延需要置位
        if [ $(($1 & 4)) == "4" ]; then
            iwpriv wlan4 set MUTxRxEnable=1
            iwpriv wlan4 set set_muru_dlul=0:1:15:15
            iwpriv wlan4 set muruDbgInfo=7-4
            iwpriv wlan4 set muruDbgInfo=6-0
            iwpriv wlan4 set muruDbgInfo=9-0
            iwpriv wlan4 set DisConnectAllSta=1
        else
            iwpriv wlan4 set APBE=1:1:1
        fi
    fi
    
    if [ $m == "mt7915" ]; then
        iwpriv wlan4 set veriwaveEn=0
        iwpriv wlan4 set multiclient_enhance=0
        iwpriv wlan4 set MaxStaNum=60
        iwpriv wlan0 set tempraproenable=0
        iwpriv wlan4 set tempraproenable=0
        iwpriv wlan4 set rxnoreorder=1
        # 适配处理
        # bit0:固定速率
        # bit1:RTS一直重传
        # bit2:优化路径
        iwpriv wlan4 set multiclient_enhance=$1
    fi
    
    if [ $m == "mt7663_ap" ]; then
        iwpriv wlan4 set veriwaveEn=0
        iwpriv wlan4 set multiclient_enhance=0
        iwpriv wlan4 set tempraproenable=0
        #iwpriv wlan4 set PowerDropCtrl=1
        echo "echo g_ulwlan_fwd_packet_tx_limit=FA000 >/proc/tm/shell &" > /var/wt.sh;/var/wt.sh
        iwpriv wlan4 set multiclient_enhance=$1
    fi
    
    if [ $m == "mt7603e_ap" ]; then
        iwpriv wlan0 set veriwaveEn=0
        iwpriv wlan0 set TxPower=1
        iwpriv wlan0 set specbintval=1000
        iwpriv wlan0 set multiclient_enhance=1
        iwpriv wlan0 mac 10614=52235fb8,10500=7FFFFFFF,11500=7FFFFFFF,1050c=81818181,1150c=81818181
        iwpriv wlan0 set FixedTxMode=HT
        iwpriv wlan0 set HtMcs=15
        iwpriv wlan0 set ForceSGI=1
        iwpriv wlan0 set ForceShortGI=1
        iwpriv wlan0 mac 21240=18181818;iwpriv wlan0 mac 21244=18181818;iwpriv wlan0 set ForceTxCnt=24
        iwpriv wlan0 set HtProtect=0
        iwpriv wlan0 mac 21254=fe0fffff
        iwpriv wlan0 mac 21250=00080000
        iwpriv wlan0 mac 2169c=80783c82
        iwpriv wlan0 set APBE=1:1:1
        iwpriv wlan0 set pse_dbg=0
        iwpriv wlan0 set TxBurst=0;iwpriv wlan0 mac 21614=FFFF0000
        iwpriv wlan0 set ShortRetry=31
        iwpriv wlan0 set TxPreamble=1
    fi
done

rm /var/wt.sh

# 关闭不用的ssid
# if [ "$2" == "1" ];then
# ifconfig wlan4 down
# else
# ifconfig wlan0 down
# fi
ifconfig wlan5 down
ifconfig wlan6 down
ifconfig wlan7 down

# 禁止内核打印
# echo 0 > /proc/sys/kernel/printk
