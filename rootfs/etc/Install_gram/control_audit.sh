#!/bin/sh

GRAM_RUN_PATH="/tmp/run"

GRAM_INSTALL_PATH="/tmp"
#start_c=${0:0:1}

GRAM_APPS_PATH="${GRAM_INSTALL_PATH}/apps"

GRAM_SCRIP_PATH="${GRAM_APPS_PATH}/gram/run_env/script"
auth_status=${2:-}
mkdir -p "/tmp/gram" 2>/dev/null
mkdir -p "${GRAM_RUN_PATH}" 2>/dev/null

#export LD_LIBRARY_PATH=$LD_LIBRARY_PATH:/system/lib/

start_c=`echo $0 | sed -r 's/^(.{1})(.+)/\1/g'`
if [ "$start_c" = "/" ] ; then
    dir=${0%/*}
    if [ "$dir" = "" ] ; then
        dir="/"
    fi
elif [ "$start_c" = "." ]; then
# tmp=${0:2}
tmp=`echo $0 | sed -r 's/^(.{2})(.+)/\2/g'`
    val=`echo $tmp | grep -c "/"`
    if [ $val -eq 0 ] ; then
        tmp=""
    else
        tmp=${tmp%/*}
    fi
    dir=`pwd`"/"${tmp}
else
    val=`echo $0 | grep -c "/"`
    if [ $val -eq 0 ] ; then
        tmp=""
    else
        tmp=${0%/*}
    fi
    dir=`pwd`"/"${tmp}
fi

show_help(){                                                                                              
    echo "Usage: $0"                                                                          
    echo "  $0 --start"                                                                         
    echo "  $0 --stop"                                                     
    echo "  $0 --restart"   
    echo "  $0 --stop_clean"   
    exit                                                                                      
} 

stop_all()
{
	
    if [ -f "${GRAM_RUN_PATH}/InstallGramDog.pid" ] ; then
        pid=`cat ${GRAM_RUN_PATH}/InstallGramDog.pid`
        kill -9 $pid
    fi
    PID_FILE=${GRAM_RUN_PATH}/gram_watchdog.pid
    if [ -f "$PID_FILE" ] ; then
           pid=`cat $PID_FILE`
           kill -9 $pid
    else
	killall -9 gram_watchdog.sh 1>/dev/null 2>/dev/null
    fi

    #killall -9 InstallGram.exe 1>/dev/null 2>/dev/null
    if [ -f "${GRAM_RUN_PATH}/InstallGram.pid" ] ; then
 	pid=`cat ${GRAM_RUN_PATH}/InstallGram.pid`
	kill -9 $pid
    else
	killall -9 InstallGram.exe 1>/dev/null 2>/dev/null
    fi
 
    
    killall rzx_wifidog 1>/dev/null 2>/dev/null
    sleep 1 
    killall -9 rzx_wifidog 1>/dev/null 2>/dev/null
    killall -9 nsdpf 1>/dev/null 2>/dev/null
    
    killall -9 ApControlCenter.exe 1>/dev/null 2>/dev/null
    if [ -f "${GRAM_RUN_PATH}/ApControlCenter.pid" ] ; then
	pid=`cat ${GRAM_RUN_PATH}/ApControlCenter.pid`
	kill -9 $pid
    else
	killall -9 ApControlCenter.exe 1>/dev/null 2>/dev/null
    fi
}

start_all()
{
    mkdir -p ${GRAM_RUN_PATH} 
    cd $dir
    ./InstallGramDog.sh 1>/dev/null 2>/dev/null &
    echo "AUTH_MODE=${auth_status}" > /tmp/gram/authstatus &
}

restart_all()
{
    stop_all    
    sleep 10
    start_all
}
                                                                                 
clean_gram()
{
    rm -rf ${GRAM_INSTAL_PATH}/gram
    rm -rf ${GRAM_APPS_PATH}/*
}

if [ $# -eq 0 ];then  
    show_help
    exit 0                                                                          
fi  

case "$1" in                                                                              
        --start) start_all ;;                                                     
        --stop) stop_all ;;
        --restart) restart_all ;;
        --stop_clean)
            stop_all
            clean_gram
            ;;
        *) show_help ;;                                                          
esac 

exit 0
