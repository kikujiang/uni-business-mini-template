#!/usr/bin/perl



###########################################################
####### 2D serial ID checking script (Using ULSD)  ########
###########################################################
####### Rev 1.0    - SANJAYK.  01/16/09 
####### Rev 1.1    - SanjayK   01/21/09 
####### Rev 2.0    - SanjayK   02/26/09 
#######				- No Alert on nil OPN
#######				- No SoftBin Checking
####### Rev 2.1    	- 03/03/09 SanjayK
#######				- Add more Info
####### Rev 2.2    	- 03/06/09 SanjayK
#######				- wrong idv pickup when query fail
####### Rev 2.3    	- 04/07/09 SanjayK
#######				- No Cheking for R Lots (Amsa)
####### Rev 2.4         - 04/07/09 Eugene 
#######                         - Move R Lots to junk folder 
####### Rev 2.5         - 05/18/09 SanjayK 
#######                         - query missing IDV from DIS 
#######                         - Exclude RevE
####### Rev 2.6		- 05/22/09 Ronald
#######				- add one time retry if such case (-8888) happens
####### Rev 2.7         - 12/03/10 Eugene
#######                         - Extract configurable options to config file (unfuse_ULSD_config.xml)
#######                         - Added Auto Lot Hold Feature for potential unfuse lot.
####### Rev 2.8         - 04/11/10 Eugene
#######                         - added retry for connection timeout
#######                         - added performance logging for each lot
#######Rev 2.9          -07/13/11 Ila
#######                         - added the timeout period in the ulsd_client query 
#######Rev 3.0          -08/02/11 Ila
#######                         - Changes related to SGPGSSSW-10(moved the timeout limit to config)
#######                         - Added safety net feature.
#######                         - Add number of retry for timeout, put it to configurable file.
#######                         - Changes related to new ulsd_client to match the script output.-SGPGSSSW-37
#######                         - Change in the ins string added ...|6550|UNFUSE(one more hold location is added).
#######Rev 3.0.1          -09/12/11 Ila
#######                         - 	Fixed the SunOS non-compatibility issue.
#######                         - 	Enable unfuse checking even IDV is empty.
#######Rev 3.1            -09/27/11 Ila
#######                         - 	Implement safetynet for SGP,PNG,SUZ.
#######                         - 	Implement Auto Hold for SPIL. 
#######Rev 3.2            -12/19/11 Ila
#######                         - 	Implement Auto Hold for CAMS4.5 parallel run.                       
#######Rev 3.3           -12/27/11 Ila
#######                         - 	avoid OPN checking for 2DSRT file with NIL in filename.
#######Rev 3.4           -02/07/12 Ila
#######                         - 	Disable safetyNet in cams3.4 . 
#######Rev 3.5 			     -02/04/12 CH
#######							           - 	Include multiple log result features
#######Rev 3.6 			     -25/04/12 Ila
#######							           - Random selection of ulsd socket to query ULSD.
#######                        - When Fail Harbin is return, all the four sockets are queried to have more reliable data.
###########################################################


BEGIN { 
use XML::Simple;
use FindBin;
$prgdir = $FindBin::Bin;
$setupfile = "${prgdir}/unfuse_ULSD_config.xml";
my $simple = XML::Simple->new (ForceArray => 0, KeyAttr => ['value'], KeepRoot => 0);
my $setup_data = $simple->XMLin($setupfile);
#$ENV{'LD_LIBRARY_PATH'}="/lib:/usr/lib:/usr/local/lib:/usr/ccs/lib:/usr/sfw/lib";
$ENV{LD_LIBRARY_PATH} .= $setup_data->{MainScriptSetup}->{ldLibraryPath};
$ENV{ORACLE_HOME} .= $setup_data->{MainScriptSetup}->{oracleHome};
$ENV{PATH} .= $setup_data->{MainScriptSetup}->{PATH};

}
use File::Path;
use File::Copy;
use Storable;
use Net::SMTP;
use Net::FTP;
use threads;
use DBI;
use Time::HiRes qw(gettimeofday tv_interval);

my $simple = XML::Simple->new (ForceArray => 0, KeepRoot => 0);
my $setup_data = $simple->XMLin($setupfile, keyattr => ['value']);

#$ENV{'LD_LIBRARY_PATH'}="/lib:/usr/lib:/usr/local/lib:/usr/ccs/lib:/export/home/dataflow/kdfs/kdf_bin/kdf2dis/kdflib/latest/bin_sparc:/usr/sfw/lib";
require "$prgdir/Lite.pm";

#my $debug = $setup_data->{MainScriptSetup}->{debug};
my $debug = 0;
$ftfuseQuery = $setup_data->{MainScriptSetup}->{FTFUSEQuery};
$fuse1Query = $setup_data->{MainScriptSetup}->{FUSE1Query};
$skipQMSFlag = $setup_data->{MainScriptSetup}->{skipQMSFlag};
$NewBom = $setup_data->{MainScriptSetup}->{NewBom};
$site = $setup_data->{MainScriptSetup}->{site};
$admin = $setup_data->{Admin};

$now_t=`date +%Y%m%d`; chomp $now_t;
$auto_hold=$setup_data->{AutoHoldConfig}->{autoHold};
$insLocation=$setup_data->{AutoHoldConfig}->{insLocation};
$cams45insLocation=$setup_data->{AutoHoldConfig}->{cams45insLocation};
$safetyNetLocation =  $setup_data->{SafetyNetConfig}->{safetyNetLocation};
#$safetyNetLocation45 =  $setup_data->{SafetyNetConfig}->{safetyNetLocation45};
$ftp_server =   $setup_data->{SafetyNetConfig}->{loginCredential}->{ftpServer};
$ftp_user  =   $setup_data->{SafetyNetConfig}->{loginCredential}->{ftpUser};
$ftp_pass =  $setup_data->{SafetyNetConfig}->{loginCredential}->{ftpPass};

$safetyNet = $setup_data->{SafetyNetConfig}->{safetyNet};
$csv_info_keeping=$setup_data->{UnfuseArchive}->{cvsPath};
$ubsDISPath=$setup_data->{UnfuseArchive}->{ubsDISPath};
$ateDISPath=$setup_data->{UnfuseArchive}->{ateDISPath};

my $driver = $setup_data->{KDSGlobalDB}->{driver};
my @db_host = &return_unique(@{$setup_data->{KDSGlobalDB}->{Socketservers}});
my $db_sid = $setup_data->{KDSGlobalDB}->{sid};
my $db_port = $setup_data->{KDSGlobalDB}->{port};

my $dsn = "dbi:$driver:host=$db_host[0];sid=$db_sid;port=$db_port";
my $kdsuserid = $setup_data->{KDSGlobalDB}->{username};
my $kdspassword = $setup_data->{KDSGlobalDB}->{password};

my $timeout_secs = $setup_data->{ULSDConfig}->{Connection}->{timeout}; ##For SGPGSSSW-10
my $retry_count  = $setup_data->{ULSDConfig}->{Connection}->{retry}; ##For SGPGSSSW-10

$twoD_incoming=$setup_data->{MainScriptSetup}->{incomingLog};
$log_file="$setup_data->{UnfuseArchive}->{logPath}/${now_t}_UNFUSED_ULSD.log";
$result_n = ".RESULT";
$To_list = "$setup_data->{Customers}";chomp($To_list);

my $ulsd_port="$setup_data->{ULSDConfig}->{port}";


@list_file=`ls -rt $twoD_incoming/*.log`;
@pFolder=`ls $twoD_incoming`;
$tester=`hostname`;  chomp $tester;
$idv="Null";
$oper="Null";
$status="Null";

foreach (@pFolder){
	chomp($_);
	if ($_ =~ /TMP_${tester}_5710/){	
		print "Exiting as process is runnning...\n";
		#exit(0);
	}
}

my $pPath;
my $outFile;

my @servers = &return_unique(@{$setup_data->{ULSDConfig}->{Socketservers}});
my @kdsservers;
my @kdsglobaldb;
my @kdsquery;
my $threadperhost=8;


foreach $twoD_file(@list_file){
	chomp $twoD_file;
	next() unless (-e $twoD_file);
	$fname = $twoD_file;
	$fname =~ s/$twoD_incoming//g; $fname =~ s/\///g;
	$now_now=`date +%Y%m%d%H%M%S`;chomp $now_now;
	$ftpStatus=0;
	($lot,$fopn,$fidv)=split("_",$fname);

	$sub_lot = substr($lot,0,3);

	#prepare backup dir
	if (!(-d "$csv_info_keeping/$sub_lot/")){
		mkpath("$csv_info_keeping/$sub_lot/",755);     
	}
	if (!(-d "$csv_info_keeping/$sub_lot/$lot/")){
		mkpath("$csv_info_keeping/$sub_lot/$lot/",755);     
	}

	print "[] File: $fname\n" if $debug==1;

	$start_p = [gettimeofday];

	## handle dir error
	if (-d "$twoD_incoming/$twoD_file" || $fname=~/.tmp/){
		next;
	}

#	skip R lot
#	if ( (uc(substr($lot,0,1))) eq "R"){ 
#		$status="Skip-RLot";
#		&do_cleanup_skip($fname);
#		&log_info();
#		next;
#	};
  
#	if ($fidv !~ /nil/i){
#	$idv=$fidv;
#	}else{
		$idv=&get_idv_from_dis($lot);
#	}

	## exclude RevE from checking - JIRA []
	if (($idv=~m/^8260/)||($idv=~m/^8660/)||($idv=~m/^1460/)){
		print "[] Skiping checking for $idv\n" if $debug==1;
		$status="Skip-RevEIdv";
		&do_cleanup_skip($fname);
		&log_info();      
		next;
	}elsif ($idv eq ""){
		$idv="NA";
	};

	$pPath = "$twoD_incoming/TMP_${tester}_${idv}_${now_now}";  
	$mk_dir=`mkdir $pPath`;
	$mv_file=`mv "$twoD_file" $pPath`;
	print "[] WorkSpace: $pPath \n" if $debug==1;

	$result_count = 1;
	if ( -d "$csv_info_keeping/$sub_lot/$lot/"){
		$result_count = `ls $csv_info_keeping/$sub_lot/$lot/*.log.RESULT* | wc -l` + 1;
	## print "$result_count";
	}
	 
	$outFile = $fname . $result_n ."_$result_count";
	## print $outFile;

	open (FILEO,">>$pPath/$outFile");

	@all_list = `cat $pPath/$fname`;

	$count=0;
	#&getLiveHost($ulsd_port);

	$oper="UBS-FUSE";
	$oper="FT-FUSE" if ($idv =~ /$ftfuseQuery/);
	$oper="FUSE1" if ($idv =~ /$fuse1Query/);

	foreach $line (@all_list){
		chomp $line;
		($sr,$opnid)=split("\\|",$line);
		$count++;
		
		print "\t[$count] Serial-OPN: $sr $opnid\n" if $debug==1;
		my @servers = &getLiveHost($setup_data->{ULSDConfig}->{port}, &return_unique(@{$setup_data->{ULSDConfig}->{Socketservers}}));
		my $rand_server = int(rand($#servers+1));
		my $host = $servers[$rand_server];
		print "ULSD query host : $host \n"  if $debug==1;
	   	
		$result_final = &ulsd_check($sr,$opnid,$host,$ulsd_port,$timeout_secs,$retry_count,$oper);
		#add one time retry if such case (-8888) happens
  		
		print "\t\t[] Final Result: $result_final\n" if $debug==1;
		print FILEO "$now_now,$tester,$fname,$sr,$result_final,$host,$oper\n"; 
		
		#last if $count > 4;
	}


	close (FILEO);

	$IDV_sub = substr($idv,0,4);

	#Check for failure
	@fail_units = `grep FAIL $pPath/$outFile | cut -d ',' -f4 | sort -u`;
	@fail_units_detail = `grep FAIL $pPath/$outFile | cut -d ',' -f4,5,7 | sort -u`;
	@pass_units = `grep PASS $pPath/$outFile | cut -d ',' -f4,5 | sort -u`;
	$fail_count = @fail_units;
	$pass_count = @pass_units;

	#@pass_units_hb1 = `grep PASS-FUSED-1 $pPath/$outFile | cut -d ',' -f4,5 | sort -u`;
	#@pass_units_hb2 = `grep PASS-FUSED-2 $pPath/$outFile | cut -d ',' -f4,5 | sort -u`;
	#$pass_count_hb1 = @pass_units_hb1;
	#$pass_count_hb2 = @pass_units_hb2;

	$status="Checked-PASS";
	## print "$fail_count,$pass_count,$safetyNet,$auto_hold,$fname,$site"; 
	#send Alert Email
	if ($fail_count > 0 ){
		&send_email($lot,$count,$fail_count,$auto_hold,\@fail_units_detail);
		$status="Checked-FAIL";
		if ($auto_hold eq "ON"){
			$LOT_fws=lc($lot);
			$datetime=`date +%Y%m%d%H%M%S`;chomp $datetime;
		   	$log_mes_file= "${insLocation}/${LOT_fws}_${datetime}.ins";
		   	$log_mes_file1="${cams45insLocation}/${LOT_fws}_${datetime}.ins";
   			$rm_msg=`rm -f $log_mes_file 2>&1`;
   			$log_fmes=`touch $log_mes_file`;
   			$log_fmes=`chmod 777 $log_mes_file`;
   			if($site eq "SPIL" || $site eq "SCC"){
   			$log_fmes_ins=`echo "${lot}|8010|UNFUSEHLD|OPN|N" >> $log_mes_file`;
   			}else{
	   			##$log_fmes_ins=`echo "${lot}|9014|OPNHLD|OPN|N|6550|UNFUSE" >> $log_mes_file`;
				if ($site eq "PNGAMD"){
	   				$log_fmes_ins1=`echo "${lot},UNFHLD,6550,UNFuse checker hold" >> $log_mes_file1`;
				}else{
					$log_fmes_ins1=`echo "${lot},UNFHLD,,UNFuse checker hold" >> $log_mes_file1`;
				}
       			}
		}

   		#HOLD LOT   
   
	}elsif($pass_count > 0){
		if ($safetyNet eq "ON"){  
			if($site ne "SPIL" && $site ne "SCC"){
				if($IDV_sub eq 9400){
       					@pass_units_hb1 = `grep PASS-FUSED-1 $pPath/$outFile | cut -d ',' -f4,5 | sort -u`;
        				@pass_units_hb2 = `grep PASS-FUSED-2 $pPath/$outFile | cut -d ',' -f4,5 | sort -u`;
        				$pass_count_hb1 = @pass_units_hb1;
        				$pass_count_hb2 = @pass_units_hb2;
					if($pass_count_hb1 ne 0 && $pass_count_hb2 ne 0){
               					&send_email($lot,$count,$fail_count,$auto_hold,\@fail_units_detail);
                				$status="Checked-FAIL";
                				if ($auto_hold eq "ON"){
                        				$LOT_fws=lc($lot);
                        				$datetime=`date +%Y%m%d%H%M%S`;chomp $datetime;
                        				$log_mes_file= "${insLocation}/${LOT_fws}_${datetime}.ins";
                        				$log_mes_file1="${cams45insLocation}/${LOT_fws}_${datetime}.ins";
                        				$rm_msg=`rm -f $log_mes_file 2>&1`;
                        				$log_fmes=`touch $log_mes_file`;
                        				$log_fmes=`chmod 777 $log_mes_file`;
                        				if($site eq "SPIL" || $site eq "SCC"){
                        					$log_fmes_ins=`echo "${lot}|8010|UNFUSEHLD|OPN|N" >> $log_mes_file`;
                        				}else{
                                				##$log_fmes_ins=`echo "${lot}|9014|OPNHLD|OPN|N|6550|UNFUSE" >> $log_mes_file`;
                                				if ($site eq "PNGAMD"){
                                        				$log_fmes_ins1=`echo "${lot},UNFHLD,6550,UNFuse checker hold" >> $log_mes_file1`;
                                				}else{
                                        				$log_fmes_ins1=`echo "${lot},UNFHLD,,UNFuse checker hold" >> $log_mes_file1`;
                                				}
                        				}
                				}
					}
				}
				
				##	$LOT_fws=lc($lot);
				my $siteId = $setup_data->{SafetyNetConfig}->{camstarSiteId};
				my $tx = "SLTA";
				my $SLTA_ATTR_NO = "8000";
				my $SLTA_ATTR_VALUE ="N";
				my $lot_safety = $lot;
				my $lot_safety1 = "${lot}.1";
				my $lot_safety2 = "${lot}.1.1";
				## print "lotid:$lot_safety \n";
				$sitelen_const = 6;
				$txlen_const = 4;
				$lotlen_const = 40;
				$SLTA_ATTR_NO_len_const = 4;
				$SLTA_ATTR_VALUE_len_const = 10;
				$datetime=`date +%Y%m%d%H%M%S`;chomp $datetime;
				# if ($idv =~ /$fuse1Query/) 
				if(($IDV_sub eq 1010) || ($IDV_sub eq 1020) || ($IDV_sub eq 1030) || ($IDV_sub eq 1120) || ($IDV_sub eq 1140) || ($IDV_sub eq 1142) || ($IDV_sub eq 1150) || ($IDV_sub eq 1151) || ($IDV_sub eq 1152) || ($IDV_sub eq 1153) || ($IDV_sub eq 1170) || ($IDV_sub eq 1171) || ($IDV_sub eq 1180) || ($IDV_sub eq 1181) || ($IDV_sub eq 1190) || ($IDV_sub eq 1220) || ($IDV_sub eq 1240) || ($IDV_sub eq 1290) || ($IDV_sub eq 1291) || ($IDV_sub eq 1292) || ($IDV_sub eq 1293) || ($IDV_sub eq 1330) || ($IDV_sub eq 1331) || ($IDV_sub eq 1332) || ($IDV_sub eq 1333) || ($IDV_sub eq 1370) || ($IDV_sub eq 1621) || ($IDV_sub eq 1410) || ($IDV_sub eq 1510) || ($IDV_sub eq 1520) || ($IDV_sub eq 1530) || ($IDV_sub eq 1531) || ($IDV_sub eq 1540) || ($IDV_sub eq 1600) || ($IDV_sub eq 1610) || ($IDV_sub eq 1620) || ($IDV_sub eq 1660) || ($IDV_sub eq 1661) || ($IDV_sub eq 1662) || ($IDV_sub eq 1665) || ($IDV_sub eq 1666) || ($IDV_sub eq 1667) || ($IDV_sub eq 1810) || ($IDV_sub eq 1820) || ($IDV_sub eq 1833) || ($IDV_sub eq 1840) || ($IDV_sub eq 1841) || ($IDV_sub eq 1842) || ($IDV_sub eq 1843) || ($IDV_sub eq 1844) || ($IDV_sub eq 1845) || ($IDV_sub eq 1846) || ($IDV_sub eq 1847) || ($IDV_sub eq 1848) || ($IDV_sub eq 1849) || ($IDV_sub eq 1900) || ($IDV_sub eq 1902) || ($IDV_sub eq 1930) || ($IDV_sub eq 1931) || ($IDV_sub eq 1932) || ($IDV_sub eq 1940) || ($IDV_sub eq 1941) || ($IDV_sub eq 2000) || ($IDV_sub eq 2001) || ($IDV_sub eq 2020) || ($IDV_sub eq 2040) || ($IDV_sub eq 2041) || ($IDV_sub eq 2047) || ($IDV_sub eq 2049) || ($IDV_sub eq 2250) || ($IDV_sub eq 1834) || ($IDV_sub eq 2300)){
				$fileName ="${lot_safety1}_${datetime}.ws";
				##print "file:$fileName<br>";
				$log_dat_file =  "$pPath/$fileName";
				$remoteLoc ="${safetyNetLocation}/${fileName}";
				#$remoteLoc1 ="${safetyNetLocation45}/${fileName}";
				$siteId .= (" " x ($sitelen_const - length($siteId)));
				$lot_safety1 .= (" " x ($lotlen_const - length($lot_safety1)));
				##  print "lotid:$lot_safety \n";
				$SLTA_ATTR_VALUE .= (" " x ($SLTA_ATTR_VALUE_len_const - length($SLTA_ATTR_VALUE)));
				`echo "${siteId}${tx}${lot_safety1}${SLTA_ATTR_NO}${SLTA_ATTR_VALUE}" >> $log_dat_file`;
				`chmod 777 $log_dat_file`;
				}
				else{ 
					if(($IDV_sub eq 1390)) {
					$fileName ="${lot_safety2}_${datetime}.ws";
					$log_dat_file =  "$pPath/$fileName";
					$remoteLoc ="${safetyNetLocation}/${fileName}";
					$siteId .= (" " x ($sitelen_const - length($siteId)));
					$lot_safety2 .= (" " x ($lotlen_const - length($lot_safety2)));
					$SLTA_ATTR_VALUE .= (" " x ($SLTA_ATTR_VALUE_len_const - length($SLTA_ATTR_VALUE)));
					`echo "${siteId}${tx}${lot_safety2}${SLTA_ATTR_NO}${SLTA_ATTR_VALUE}" >> $log_dat_file`;
					`chmod 777 $log_dat_file`;
					}
					else
                		        {$fileName ="${lot_safety}_${datetime}.ws";
					$log_dat_file =  "$pPath/$fileName";
					$remoteLoc ="${safetyNetLocation}/${fileName}";
					$siteId .= (" " x ($sitelen_const - length($siteId)));
					$lot_safety .= (" " x ($lotlen_const - length($lot_safety)));
					$SLTA_ATTR_VALUE .= (" " x ($SLTA_ATTR_VALUE_len_const - length($SLTA_ATTR_VALUE)));
					`echo "${siteId}${tx}${lot_safety}${SLTA_ATTR_NO}${SLTA_ATTR_VALUE}" >> $log_dat_file`;
					`chmod 777 $log_dat_file`;
					}
				}
				#print Dumper($data) . "\n";
#				##copy to ftp location
#           	 
#				&ftp_init();	
#				##$ftp->put("$log_dat_file","$remoteLoc") or $retry=1;
#				$ftp->put("$log_dat_file","$remoteLoc1") ;
#				if ($ftp->message =~/Transfer complete/){
#					$ftpStatus=1;
#				}
#				##$ftp->site("CHMOD 777 ${safetyNetLocation}/${fileName}") or print HTML  "can't change sub lot's permission\n";
#				$ftp->site("CHMOD 777 ${safetyNetLocation45}/${fileName}") or print "can't change sub lot's permission\n";            
#				$ftp->quit;
				#copy to camstar location
				#copy("$log_dat_file","$remoteLoc") ;
				#`chmod 777 $remoteLoc`;
				### Copy lot release ws file to Camstar
				### For SONY product will require to wait for ChipUniqueID result before releasing the lot.
				if(($IDV_sub eq 9000) || ($IDV_sub eq 9100) || ($IDV_sub eq 9210) || ($IDV_sub eq 9220) || ($IDV_sub eq 1120) || ($IDV_sub eq 1510)) {
					`rm -rf $log_dat_file`;
				}else{
					copy("$log_dat_file","$remoteLoc") ;
					`chmod 777 $remoteLoc`;
				}   
    			}else{
    				$LOT_fws=lc($lot);
    				$datetime=`date +%Y%m%d%H%M%S`;chomp $datetime;
    				$log_mes_file= "${insLocation}/${LOT_fws}_${datetime}.ins";
       				$rm_msg=`rm -f $log_mes_file 2>&1`;
       				$log_fmes=`touch $log_mes_file`;
       				$log_fmes=`chmod 777 $log_mes_file`;
       				$log_fmes_ins=`echo "${lot}|8010|UNFUSEPASS|OPN|N" >> $log_mes_file`;
			}
		}
	}
	$end_p = [gettimeofday];   
	my $elapsed_w = tv_interval $start_p, $end_p;
	$elap_w = sprintf "%4f", $elapsed_w;
  
	&do_cleanup();
	&log_info();  
}

############################################################################
sub do_cleanup{   
	$clean_up = `mv $pPath/*.log* $csv_info_keeping/$sub_lot/$lot/ 2>&1`;
	$clean_up = `mv $pPath/*.ws* $csv_info_keeping/$sub_lot/$lot/ 2>&1`;
	print "\t\t[A] Dir Cleaning:$clean_up\n" if $debug==1;
#	delete working dir
	$clean_up=`rm -rf "$pPath" 2>&1`;
	print "\t\t[B] Dir Cleaning:$clean_up\n" if $debug==1;	
}

sub do_cleanup_skip{   
	$clean_up = `mv $twoD_incoming/$fname $csv_info_keeping/$sub_lot/$lot/ 2>&1`;
	print "\t\t[A] Dir Cleaning for skip:$clean_up\n" if $debug==1;
}

sub log_info{
	#write log
	open (FILEO,">>$log_file");
	chomp($opnid);
	$opnid =~ s/\r//g;
	print FILEO "$now_now,$tester,$twoD_file,$lot,$count,$fail_count,$opnid,$idv,$oper,$status,$elap_w,$ftpStatus\n"; 
	print "$now_now,$tester,$twoD_file,$lot,$count,$fail_count,$opnid,$idv,$oper,$status,$elap_w,$ftpStatus\n";
	close (FILEO);
	print "\t\t[] Logging:$log_file\n" if $debug==1;
}

sub send_email {
	my $e_lot = shift;
	my $e_tc = shift;
	my $e_fc = shift;
	my $e_lh = shift;
	my @e_fUnits = shift;
	my $server = "";
	$invalid="";
	##if($fname=~/nil/){$invalid="<font color=red>Possible Invalid Alert!<\/font>";return 1;};
	##if($fname=~m/nil/i){$invalid="<font color=red>Possible Invalid Alert!<\/font>";return 1;};
	@customers = split(",",$To_list);
	my $alert_group = join (",", @customers);
	my $mail_text = "<font size=4 color=red><b> UNFUSE UNITS DETECTED </b></font><br>\n";
	$mail_text = $mail_text . "<style type='text/css'> table {border: 1px solid orange} td {background-color:#FFFFCC;font-size:12px} </style>"; 
	$mail_text = $mail_text . "<table><tr><td colspan=2><b>INFO</b>\n";
	$mail_text = $mail_text . "<tr><td>TEST-SITE: <td><i>$site </i>";
	$mail_text = $mail_text . "<tr><td>LOT: <td><i>$e_lot</i>";
	$mail_text = $mail_text . "<tr><td>IDV: <td><i>$idv</i>";
	$mail_text = $mail_text . "<tr><td>OPER: <td><i>UBS-FUSE</i>";
	$mail_text = $mail_text . "<tr><td>OPN: <td><i>$opnid</i>";
	$mail_text = $mail_text . "<tr><td>FILE: <td><i>$fname</i>";
	$mail_text = $mail_text . "<tr><td>FAIL-QTY: <td><i>$e_fc units out of $e_tc</i>&nbsp;$invalid";
	$mail_text = $mail_text . "<tr><td>FAIL-TYPE: <td><i>QMS Fuse Checking</i>";
	$mail_text = $mail_text . "<tr><td>FAIL-SYSTEM: <td><i>UBS</i>";
	$mail_text = $mail_text . "<tr><td>ACTION: <td><i>Auto-lot-hold is $e_lh</i>";
	$mail_text = $mail_text . "<tr><td>STATUS: <td><i>OPEN</i>";
	$mail_text = $mail_text . "<tr><td>DISPOSITION: <td><i><a href='http://myteamssgp/sites/MME/ops/Process%20Control/Procedures/Fuse/Unfuse/ATE%20UNFUSED%20disposition%20Shift%20RevA.doc'>Ref Link</a></i>";
	$mail_text = $mail_text . "</tr></table><hr>";
	  
	$mail_text = $mail_text . "<table><tr><td colspan=2><b>Details</b>";
	foreach $li (@fail_units_detail){
		($uu,$ff, $step)=split(",",$li);
		$mail_text = $mail_text . "<tr><td align=center><font size=2 color=blue>" . $uu . "</font></td><td align=center><font size=2 color=red>" . $ff . "-$step</font></td>";
	}
	$mail_text = $mail_text . "</tr></table>";
	$mail_text = $mail_text . "<p></br><br><font size=2 color=#0011AA>Feedback(Operation): mailto:dl.sgp_ManufOps_ManufEngg_shift\@amd.com</font>";
	$mail_text = $mail_text . "<br><font size=2 color=#0011AA>Feedback(System): mailto:$admin</font>";
	$server = $setup_data->{EmailConfig}->{SMTP};
	$from = $setup_data ->{EmailConfig}->{From};
	print "\t\t[] Sending email...\n" if ($debug == 1);
	$subject ="ACTION required : $site UNFUSED units found for LOT ($lot)- FROM ($fname)";
	chomp($admin);
	chomp($alert_group);
	$msg = MIME::Lite->new(From	=> $from,
						To		=> $alert_group,
						Subject	=> $subject,
						Type	=> 'TEXT',
						#Type	=> 'multipart/mixed',
						Data	=> $mail_text);

	$msg->attr("content-type"         => "text/html");
	$msg->attr("content-type.charset" => "US-ASCII");
	$msg->add('X-Comment' => 'Info: This message was sent by $0 at $host');
	$msg->add('X-Priority' => '1');
	$msg->send('smtp', $server, Timeout=>60);
	return 1;	
}

sub ulsd_check {
	
	my $sr = shift;
	my $opn_id = shift;
	my $host = shift;
	my $port = shift;
	my $timeout = shift;  ##For SGPGSSSW-10
	my $retrycount = shift;    ##For SGPGSSSW-10
	my $oper = shift;    ##For SGPGSSSW-10
	my $option = "-unit ";
	my $q = "";

	while (my ($key, $value) = each(%{$setup_data->{ULSDConfig}->{step}})) {
		print "key: $key, value: $value->{content}\n" if $debug==1;
		$q = $q . "$sr\|$key\|$value->{content}\|";
	}
	
	my @results = &exec_query($host,$port,$option,$sr,$timeout,$retrycount,$q);

	my $ndx = 0;
	my $unitResult;

	while (my ($key, $value) = each(%{$setup_data->{ULSDConfig}->{step}})) {
		($queryStr, $retestCount) = split("$value->{content}:$key = ",$results[$ndx]);
		($queryResult, $retestCount) = split("\\]",$retestCount);
		$unitResult{$sr}{$key} = $queryResult;

		@testData = split(",",$results[$ndx]);
		chomp($testData[1],$testData[2]);
		$testData[1] =~ s/ //g;
		$testData[2] =~ s/ //g;
		$unitResult{$sr}{opn} = $testData[2] if ($testData[2] ne "");;
		$unitResult{$sr}{idv}{$key} = $testData[1] if ($testData[1] ne "");
		$ndx ++
	}
	$unitResult{$sr}{'UBS-FUSE'} = $unitResult{$sr}{'UBS-FUSE'} + 0;
	$unitResult{$sr}{'FT-FUSE'} = $unitResult{$sr}{'FT-FUSE'} + 0;
	$unitResult{$sr}{'FUSE1'} = $unitResult{$sr}{'FUSE1'} + 0;
	$unitResult{$sr}{'QMS_HST_SFFR'} = $unitResult{$sr}{'QMS_HST_SFFR'} + 0;

	print "\t[]$retrycount: $retrycount\n" if $debug==1;
	
	if ($unitResult{$sr}{'UBS-FUSE'} eq -8888 && $unitResult{$sr}{'FT-FUSE'} eq -8888 && $unitResult{$sr}{'FUSE1'} eq -8888){
		@results = &exec_query("globalsock01","3300",$option,$sr,$timeout,$retrycount,$q);
		$ndx = 0;
		while (my ($key, $value) = each(%{$setup_data->{ULSDConfig}->{step}})) {
			($queryStr, $retestCount) = split("$value->{content}:$key = ",$results[$ndx]);
			($queryResult, $retestCount) = split("\\]",$retestCount);
			$unitResult{$sr}{$key} = $queryResult;

			@testData = split(",",$results[$ndx]);
			chomp($testData[1],$testData[2]);
			$testData[1] =~ s/ //g;
			$testData[2] =~ s/ //g;
			$unitResult{$sr}{opn} = $testData[2] if ($testData[2] ne "");;
			$unitResult{$sr}{idv}{$key} = $testData[1] if ($testData[1] ne "");
			$ndx ++
		}
		$unitResult{$sr}{'UBS-FUSE'} = $unitResult{$sr}{'UBS-FUSE'} + 0;
		$unitResult{$sr}{'FT-FUSE'} = $unitResult{$sr}{'FT-FUSE'} + 0;
		$unitResult{$sr}{'FUSE1'} = $unitResult{$sr}{'FUSE1'} + 0;
		$unitResult{$sr}{'QMS_HST_SFFR'} = 500;

	}

		
	print "\t[]Socket:$host,$port,$option,$q,$results\n" if $debug==1;
	print "\t[]Result: $results\n" if $debug==1;
	
	($a,$b,$c,$d,$e,$f,$g,$h,$i,$j,$l,$m)=split(";",$results);		
	
	
	if (defined $l){
		($aa,$bb,$cc,$dd)=split("\\|",$l);
		($hb,$sb)=split(",",$dd);
		#if($idv eq "Null"){$idv=$e;}; # good idv once will do
	}else{
		$hb = "Unknown";
		$sb = "Unknown";
		$g = "Unknown";		
	}
	## print "hard Bin : $hb \n";

	if ($idv =~ /4710|4720/){ 
		if( ($unitResult{$sr}{'FT-FUSE'} ne 1 && $unitResult{$sr}{'UBS-FUSE'} ne 1) && 
		($unitResult{$sr}{'FT-FUSE'} ne 3 && $unitResult{$sr}{'UBS-FUSE'} ne 3) ){
			$result="FAIL-HardBin" . "-" . $unitResult{$sr}{'UBS-FUSE'} ;
			return $result;
		}
	}elsif ($idv =~ /5810/){
		if( $unitResult{$sr}{'UBS-FUSE'} ne 1 && $unitResult{$sr}{'FT-FUSE'} ne 1){
			$result="FAIL-HardBin" . "-" . $unitResult{$sr}{'UBS-FUSE'};
			return $result;
		}elsif ( $unitResult{$sr}{idv}{'SORT'} !~ /5810/){
			$result="FAIL-IDV-Compare" . "-" . $idv . "-" . $unitResult{$sr}{idv}{'SORT'};
			return $result;
		}
	}elsif ($idv =~ /6800/){
		if( $unitResult{$sr}{'UBS-FUSE'} ne 1 && $unitResult{$sr}{'FT-FUSE'} ne 1 ){
			$result="FAIL-HardBin" . "-" . $unitResult{$sr}{'FT-FUSE'};
			return $result;
		}elsif ( $unitResult{$sr}{idv}{'SORT'} !~ /6800/){
			$result="FAIL-IDV-Compare" . "-" . $idv . "-" . $unitResult{$sr}{idv}{'SORT'};
			return $result;
		}
	}elsif ($idv =~ /5410/){
		if( $unitResult{$sr}{'UBS-FUSE'} ne 1 && $unitResult{$sr}{'FT-FUSE'} ne 1 ){
			$result="FAIL-HardBin" . "-" . $unitResult{$sr}{'FT-FUSE'} . $unitResult{$sr}{'UBS-FUSE'};
			return $result;
		}
	}elsif ($idv =~ /9400/){
		if( $unitResult{$sr}{'FT-FUSE'} eq 1 ){
			$result = "PASS-FUSED" . "-" . $unitResult{$sr}{'FT-FUSE'} . "-" . $unitResult{$sr}{opn};
			return $result;
		}
		elsif( $unitResult{$sr}{'FT-FUSE'} eq 2 ){
			$result = "PASS-FUSED" . "-" . $unitResult{$sr}{'FT-FUSE'} . "-" . $unitResult{$sr}{opn};
                        return $result;
		}
		elsif( $unitResult{$sr}{'FT-FUSE'} ne 1 && $unitResult{$sr}{'FT-FUSE'} ne 2 ){
			$result="FAIL-HardBin" . "-" . $unitResult{$sr}{'FT-FUSE'} ;
                	return $result;
		}
	}elsif ($unitResult{$sr}{'FT-FUSE'} ne 1 && $idv =~ /$ftfuseQuery/){
		$result="FAIL-HardBin" . "-" . $unitResult{$sr}{'FT-FUSE'} ;
		return $result;
#	}elsif (($idv =~ /1120/) || ($idv =~ /1510/)){
#		if( $unitResult{$sr}{'FUSE1'} eq 1 ){
#			$result = "PASS-FUSED" . "-" . $unitResult{$sr}{'FUSE1'} . "-" . $unitResult{$sr}{opn};
#			return $result;
#		}
#		elsif( $unitResult{$sr}{'FUSE1'} eq 2 ){
#			$result = "PASS-FUSED" . "-" . $unitResult{$sr}{'FUSE1'} . "-" . $unitResult{$sr}{opn};
#                       return $result;
#		}
#		elsif( $unitResult{$sr}{'FUSE1'} ne 1 && $unitResult{$sr}{'FUSE1'} ne 2 ){
#			$result="FAIL-HardBin" . "-" . $unitResult{$sr}{'FUSE1'} ;
#               	return $result;
#		}
	}elsif ($unitResult{$sr}{'FUSE1'} ne 1 && $idv =~ /$fuse1Query/){
		$result="FAIL-HardBin" . "-" . $unitResult{$sr}{'FUSE1'} ;
		return $result;
	}elsif ($unitResult{$sr}{'UBS-FUSE'} ne 1 && $idv !~ /$ftfuseQuery/ && $idv !~ /$fuse1Query/) {
		$result="FAIL-HardBin" . "-" . $unitResult{$sr}{'UBS-FUSE'} ;
		return $result;
	}

	if ($unitResult{$sr}{'QMS_HST_SFFR'} ne 500 && $idv !~/$skipQMSFlag/){
		$result="FAIL-FuseCheckerFlag" . "-" . $unitResult{$sr}{'QMS_HST_SFFR'};
		return $result;
	}	
	if ($fopn !~ /NIL/i ){
		if ($opn_id eq ""){
			$result="FAIL-OPN" . "-" . $unitResult{$sr}{opn} . "-Null OPN at 2DSRT";
			return $result;
		}elsif (substr($unitResult{$sr}{opn},0,12) eq substr($opn_id,1,12)){ 
		}elsif (substr($unitResult{$sr}{opn},0,12) ne substr($opn_id,0,12)){ 
			$result="FAIL-OPN" . "-" . $unitResult{$sr}{opn} . "-vs-" . $opn_id;
			return $result;
		}
	}
	
	if ($idv =~ /$ftfuseQuery/){
		$result = "PASS-FUSED" . "-" . $unitResult{$sr}{'FT-FUSE'} . "-" . $unitResult{$sr}{opn};
	}elsif ($idv =~ /$fuse1Query/){
		$result = "PASS-FUSED" . "-" . $unitResult{$sr}{'FUSE1'} . "-" . $unitResult{$sr}{opn};
	}else {
		$result = "PASS-FUSED" . "-" . $unitResult{$sr}{'UBS-FUSE'} . "-" . $unitResult{$sr}{opn};
	}
	#$result = "PASS-FUSED" . "-" . $unitResult{$sr}{'FT-FUSE'} . "-" . $unitResult{$sr}{'UBS-FUSE'} . "-" . $unitResult{$sr}{opn};
	return $result;
}

sub exec_query {
	my $h = shift;
	my $p = shift;
	my $o = shift;
	my $sr = shift;
	my $timeout = shift;
	my $retry = shift;
	my $q_string= shift;
	chdir $prgdir;	
	my @result = `./ulsd_client  -server $h:$p -timeout $timeout $o -queryretries $retry \"$q_string\" | grep $sr | grep -v $h`;
	return @result;
}

sub getLiveHost {
	use strict;
	use IO::Socket;

	my $port = shift ;
	my @servers = @_ ;
	my $host = "";
	my @unresponsive_servers;


	my $idx;
	for ($idx=$#servers;$idx>=0;$idx--){
		$host = $servers[$idx];
		my $results = new IO::Socket::INET( PeerAddr => $host, PeerPort => $port, Proto => 'tcp', timeout => '5', Reuse =>1);
		print "Checking $idx,$host,$servers[$idx],$results\n" if ($debug);
		if ($results eq ""){
			push (@unresponsive_servers,$idx);
			print "Prepare Remove $host $idx\n" if ($debug);
		}
    }

	foreach $idx (@unresponsive_servers){
		print "Removing $idx $servers[$idx] \n" if ($debug);
		splice(@servers,$idx,1);
	}

	if ($#servers < 0){
		print "ERROR:NOSOCKET\n";
		my $msg="runtime error: all sockets not available! Please check $0!\n";
		send_email_to_admin($msg);
		exit(1);
	}

	return @servers;
}

sub get_idv_from_dis {
	my $lot=shift;  
	my $sub_lot=substr($lot,0,3);  
	my $idv;

	chomp($idv=soap_query($lot));
	chomp($idv=`zcat ${ubsDISPath}/${sub_lot}/${lot}/*_d.dis.Z | head -6 | tail -1`) if ($idv eq "");
	chomp($idv=`zcat ${ateDISPath}/${sub_lot}/${lot}/*_d.dis.Z | head -6 | tail -1`) if ($idv eq "");
	print "\t[IDV] got $lot $sub_lo $idv\n" if $debug==1;
	return $idv;
}

sub send_email_to_admin{
	my $data=shift;
	## $server="saspexmb4.amd.com";
	my $smtp = $setup_data->{EmailConfig}->{SMTP};
	my $from = $setup_data->{EmailConfig}->{From};
	##  print "email :$server \n";

	$msg = MIME::Lite->new(From		=> $from,
						To      	=> $admin,
						Subject		=> "Runtime error found!",
						Type		=> 'TEXT',
						#Type		=> 'multipart/mixed',
						Data		=> $data);

	$msg->attr("content-type"         => "text/html");
	$msg->attr("content-type.charset" => "US-ASCII");
	$msg->add('X-Comment' => 'Info: This message was sent by $0 at $host');
	$msg->add('X-Priority' => '1');
	$msg->send('smtp', $smtp, Timeout=>60);
}

sub return_unique {
	my @array = @_;
	my %count;
	map {$count{$_} = 1} @array;
	return sort keys(%count);
}

#################### ftp initialization function   ###############
sub soap_query{
	my $lot_id = shift;

	$uri = $setup_data->{SoapQuery}->{URI};#'http://ssgpmes12/RealTimeLotInfo_WS/lotinfoservice.asmx';
	$usr = $setup_data->{SoapQuery}->{USR};#'insiteintg';
	$pas = $setup_data->{SoapQuery}->{PASS};#'insiteintg';


	eval SOAP::Lite;
	if ($@) {warn "couldn't load $library: $@","\n";return;};

	#use SOAP::Lite 'trace', 'debug',
	use SOAP::Lite  
	on_fault => sub { my($soap, $res) = @_;
		eval { die ref $res ? $res->faultstring : $soap->transport->status };
		return ref $res ? $res : new SOAP::SOM;
	} || return;

	my $soap = SOAP::Lite
		-> uri('http://LotDetailService')
		-> on_action( sub{ join '/', 'http://LotDetailService', $_[1] })
		-> proxy($uri);

	my $header = SOAP::Header->name(AuthHeader => {
		UserName => $usr,
		Password => $pas
		})->uri('http://LotDetailService')->prefix('');

	my @params = (
		$header,
		SOAP::Data->name(lotid => $lot_id)
	);

	my $method = SOAP::Data->name('GetRealTimeLotInfo')
		->attr({xmlns => 'http://LotDetailService'});

	my $data = $soap->call($method => @params);
	#print HTML  $soap->call($method => @params)->result;

	if($data->valueof('//GetRealTimeLotInfoResult/lotnumber') ){

		$camslotdetails_hash{'lotnumber'}  = $data->valueof('//GetRealTimeLotInfoResult/lotnumber');
		$camslotdetails_hash{'operation'} = $data->valueof('//GetRealTimeLotInfoResult/operation');
		$camslotdetails_hash{'idv'} = $data->valueof('//GetRealTimeLotInfoResult/idv');
		$camslotdetails_hash{'packagetype'} = $data->valueof('//GetRealTimeLotInfoResult/packagetype');
		$camslotdetails_hash{'leads'} = $data->valueof('//GetRealTimeLotInfoResult/leads');
		$camslotdetails_hash{'datecode'} = $data->valueof('//GetRealTimeLotInfoResult/datecode');
		$camslotdetails_hash{'qty'} = $data->valueof('//GetRealTimeLotInfoResult/qty');
		$camslotdetails_hash{'programname'} = $data->valueof('//GetRealTimeLotInfoResult/programname');
		$camslotdetails_hash{'TPMajorRev'} = $data->valueof('//GetRealTimeLotInfoResult/TPMajorRev');
		$camslotdetails_hash{'TPMinorRev'} = $data->valueof('//GetRealTimeLotInfoResult/TPMinorRev');
		$camslotdetails_hash{'testcode'} = $data->valueof('//GetRealTimeLotInfoResult/testcode');
		$cams_opn = $data->valueof('//GetRealTimeLotInfoResult/opn');
		$cams_subopn = substr($cams_opn,0,12);
		$camslotdetails_hash{'opn'} = $cams_subopn;
		$camslotdetails_hash{'configid'} = $data->valueof('//GetRealTimeLotInfoResult/configid');
	}else{
		print HTML  "<tr><th class='leftcol'>Error</th><td>" . $data->faultstring . "</td></tr>";
	}

	return $data->valueof('//GetRealTimeLotInfoResult/idv');
}

#################### ftp initialization function   ###############
sub ftp_init{

##### ftp init variable   ######
##$ftp_user = "AMD\\ftp_autor"; ##
##$ftp_pw = "dev_2010";


	$server_found=1;
	if ( $ftp = Net::FTP->new($ftp_server, debug => 1 )) {
		$ftp->login($ftp_user,$ftp_pass) or die "Could not login";
		#$ftp->pasv();
		##$ftp->cwd($safetyNetLocation) ;##or die "could not cwd $safetyNetLocation";
		##$ftp->quot("cd $safetyNetLocation") or die "could not cwd $safetyNetLocation rrr";
		$ftp->binary;
		##$cur_ftp_path=$ftp->pwd() or die "could not pwd at $chosen_server";chomp $cur_ftp_path;
	
		## die "could not cwd $cur_ftp_path $safetyNetLocation" if ("$cur_ftp_path" ne "$safetyNetLocation");
		#print "Connected to $chosen_server at $cur_ftp_path ...\n";
		#sleep(10);
		$server_found=0;
	}else {
		print "$0 Could not connect to $chosen_server.\n";
		#$cmd=`$sendmail "$sender" "$receiver" "From CPG/WATERFALL FTP" "$0 Could not connect to $chosen_server.\n"`;
	}
}


exit(0);

