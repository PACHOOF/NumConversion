#!/bin/bash

# Format: X{d1,d2,...,dn}
# Params: -d: cecimal conversion
#         -b: binari conversion
#         -h: hex conversion

declare -i res=0
base=""
digits=""

helpPanel(){
  echo -e "\n[+] USAGE: ./NumConversion.sh -n <NUM> [OPTIONS]"

  echo -e "\n[+] OPTIONS:"
  echo -e "  -d\n    Convert the number <NUM> to decimal"
  echo -e "  -b\n    Convert the number <NUM> to binary"
  echo -e "  -h\n    Convert the number <NUM> to hexadecimal"
  echo -e "  -a\n    Perform all conversions for the number <NUM>"
}

applyAll(){
  decimalConv
  echo -e "\n[+] $base$digits = D$res\n"
  binaryConv
  echo -e "\n[+] $base$digits = B$res\n"
  hexConv
  echo -e "\n[+] $base$digits = H$resH\n"
}

binaryConv(){
  #convert from 'base' to binary
  #check base != B
  if [ $base == "B" ];then
    res=$digits
    return 0
  fi

  decimalConv
  declare -i div=$res
  declare -i q=2
  while [ $q -ge 2 ];do 
    q=$(($div/2))
    r=$(($div%2))
    div=$q
    resB=$r$resB
  done
  if [ $q -eq 1 ];then
    resB=1$resB
  fi

  res=resB
}

hexConv(){
  #convert from 'base' to hex
  #check base != H
  if [ $base == "H" ];then
    resH=$digits
    return 0
  fi
  decimalConv
  declare -i div=$res
  declare -i q=16
  while [ $q -ge 16 ];do 
    q=$(($div/16))
    r=$(($div%16))
    div=$q
    
    rAux="$r"
    case $rAux in 
      10) rAux="A";;
      11) rAux="B";;
      12) rAux="C";;
      13) rAux="D";;
      14) rAux="E";;
      15) rAux="F";;
      *)  rAux="$r";;
    esac

    resH=$rAux$resH
  done
  if [ $q -ne 0 ];then
    qAux="$q"
    case $qAux in 
      10) qAux="A";;
      11) qAux="B";;
      12) qAux="C";;
      13) qAux="D";;
      14) qAux="E";;
      15) qAux="F";;
      *)  qAux="$q";;
    esac
    resH=$qAux$resH
  fi
}

decimalConv(){
  #convert from 'base' to decimal
  #check base != D
  if [ $base == "D" ];then
    res=$digits
    return 0
  fi

  touch digits.txt
  digitsAux=$(echo $digits >digits.txt | rev digits.txt)
  declare -i digitAux
  declare -i b

  case $base in
    B) b=2
    ;;
    H) b=16
    ;;
    *) echo "[-] Base no encontrada";exit 1
    ;;
  esac
  
  for i in $(seq 0 $((${#digitsAux}-1))) ;do 
    digit=${digitsAux:$i:1}
    
    case $digit in 
      A) digitAux=10;;
      a) digitAux=10;;
      B) digitAux=11;;
      b) digitAux=11;;
      C) digitAux=12;;
      c) digitAux=12;;
      D) digitAux=13;;
      d) digitAux=13;;
      E) digitAux=14;;
      e) digitAux=14;;
      F) digitAux=15;;
      f) digitAux=15;;
      *) digitAux=$digit
    esac

    declare -i exp=$(($b**$i))
    let res+=$(($digitAux * $(($b**$i))))
  done
  rm digits.txt
  return 0
}


declare -i paramCount=0



while getopts "n:bhda" arg;do
  case $arg in 
    n) base=$(echo -e ${OPTARG:0:1} | tr '[a-z]' '[A-Z]');digits=$(echo -e ${OPTARG:1:${#OPTARG}});;
    b) let paramCount+=1;;
    h) let paramCount+=2;;
    d) let paramCount+=3;;
    a) let paramCount+=4;;
  esac
done

if [ $paramCount -eq 1 ];then
  binaryConv
  echo -e "\n[+] $base$digits = B$res\n"
elif [ $paramCount -eq 2 ];then
  hexConv
  echo -e "\n[+] $base$digits = H$resH\n"
elif [ $paramCount -eq 3 ];then
  decimalConv
  echo -e "\n[+] $base$digits = D$res\n"
elif [ $paramCount -eq 4 ];then
  applyAll
else
  helpPanel
fi
