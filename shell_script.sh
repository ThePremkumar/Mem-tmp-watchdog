#!/bin/bash

free_space=$(free -h | awk '/Mem:/ {print $7}')
total_space=$(free -h | awk '/Mem:/ {print $2}')

echo "Available memory: $free_space"
echo "Total memory: $total_space"

#convert

#free_space_num=$(echo $free_space | sed 's/Gi//')
free_space_num=$(echo $free_space | sed 's/[A-Za-z]*$//')
total_space_num=$(echo $total_space | sed 's/[A-Za-z]*$//')

echo "Converted free: $free_space_num"
echo "Converted total: $total_space_num"

threshold=$(( 1 * 1024 * 1024 * 1024 ))

check=$(echo "$free_space_num > $total_space_num - $threshold" | bc -l)
echo "Result: $check"

if ((check == 1 )); then
	
	tmp_val_mb=$(du -sm /tmp 2>/dev/null | awk '{print $1}')

	# Default to 0 if empty
	tmp_val_mb=${tmp_val_mb:-0}

	if [ "$tmp_val_mb" -gt 500 ]; then
		echo "/tmp is ${tmp_val_mb}MB, cleaning..."
    		rm -rf /tmp/*
    		echo "Done"
	else
    		echo "/tmp is ${tmp_val_mb}MB, no cleanup needed"
	fi


else 
	echo "Done"
fi

	
