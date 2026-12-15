// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// The mod's remote-execution whitelist (MP-05, AUTH-07). The server functions take requests from clients
// and run on the server alone; the client functions take the server's answers and run on clients alone.
// The mode is left as the game or the mission sets it. Each function is listed once it is built.
#define AGH_SERVER_FNC(var1) class AFUNC(var1) { allowedTargets = 2; jip = 0; }
#define AGH_CLIENT_FNC(var1,jip1) class AFUNC(var1) { allowedTargets = 1; jip = jip1; }

class CfgRemoteExec {
    class Functions {
        AGH_SERVER_FNC(srvGetOn);
        AGH_SERVER_FNC(srvHeight);
        AGH_SERVER_FNC(srvLeave);
        AGH_SERVER_FNC(srvHideHelper);
        AGH_SERVER_FNC(srvClimbOver);
        AGH_SERVER_FNC(srvRetrieve);
        AGH_SERVER_FNC(srvPlace);
        AGH_SERVER_FNC(srvLanding);
        AGH_SERVER_FNC(srvGunMiss);
        AGH_SERVER_FNC(srvAnim);
        AGH_CLIENT_FNC(clAnswer,0);
        AGH_CLIENT_FNC(clRelease,0);
        AGH_CLIENT_FNC(clGunLoad,0);
        AGH_CLIENT_FNC(clRopeAppeared,1);
        AGH_CLIENT_FNC(clAnim,1);
    };
};
