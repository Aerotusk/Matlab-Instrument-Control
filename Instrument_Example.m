clc
close all
clear all
%% 
PNA_hn = 'K-N5247B-57431';
filename = 'MatlabTesting.s2p';
PNA = Instrument(PNA_hn);
PNA.write("FORM:DATA ascii");
PNA.write('TRIG:SOUR MAN');
PNA.write('SENS:SWE:MODE SING');
PNA.write('MMEM:STOR:DATA:TAP "Formatted"');

PNA.write('INIT:IMM');
PNA.query('*OPC?');
PNA.write(['MMEM:STOR:DATA:SNP ' filename ',"1,3","DB",1.1']);
s2p_data = PNA.query(['MMEM:TRAN? "' filename '"']);

writelines(s2p_data,filename);

sp = sparameters(filename);