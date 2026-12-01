setenv PATH /usr/local2/synopsys/verdi_2024.09/verdi_2024/bin:$PATH
setenv PATH /usr/local2/synopsys/vcs_2024/vcs/W-2024.09-SP2-3/bin/:$PATH
setenv PATH /usr/local2/synopsys/syn_2023.12-SP51/bin:$PATH
setenv PATH /usr/local2/ADDV/gcc14/opt/rh/gcc-toolset-14/root/usr/bin:/usr/local2/ADDV/app/surfer/current/bin:/usr/local2/ADDV/app/verilator/current/bin:$PATH

setenv VCS_HOME /usr/local2/synopsys/vcs_2024/vcs/W-2024.09-SP2-3
setenv VERDI_HOME /usr/local2/synopsys/verdi_2024.09/verdi_2024

setenv LM_LICENSE_FILE 27020@enlicense5.eas.asu.edu
setenv SNPSLMD_LICENSE_FILE 27020@enlicense5.eas.asu.edu

setenv LD_LIBRARY_PATH /usr/local2/synopsys/verdi_2024.09/verdi_2024/share/PLI/VCS/linux64:/usr/lib64
setenv LD_LIBRARY_PATH /usr/local2/synopsys/verdi_2024.09/verdi_2024/platform/linux64/lib/Qt5/lib/depends/xlib:$LD_LIBRARY_PATH
setenv LD_LIBRARY_PATH /usr/local2/ADDV/gcc14/opt/rh/gcc-toolset-14/root/usr/lib64:$LD_LIBRARY_PATH
setenv PDK_DIR /usr/local2/cadence/NCSU/SRC/FreePDK45

setenv FSDB_ENABLE_CLASS 1             # Enables basic class dumping
setenv FSDB_ENABLE_EXPAND_CLASS 1      # Allows expanding class members in nWave
setenv FSDB_VARIANT_SIZE_ARRAY 1       # (Optional) Enables dumping queues/dynamic arrays inside classes
setenv VERDI_ENHANCE_DYNAMIC_OBJECT

setenv PKG_CONFIG_PATH /usr/local2/ADDV/app/verilator/current/share/pkgconfig
setenv MANPATH /usr/local2/ADDV/app/verilator/current/share/man
setenv CMAKE_PREFIX_PATH /usr/local2/ADDV/app/verilator/current
