{
  networking.proxy = {
    default = "http://192.168.64.1:7897";
    noProxy = "localhost,127.0.0.1,::1";
  };
}
