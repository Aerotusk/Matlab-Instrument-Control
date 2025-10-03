classdef Instrument
    properties
        host = '';   % Populated on instantiation
        port = 5025; % Socket port
        timeout = 3000; % LAN timeout in ms
        term = newline; % This should work for all LAN gear? 
        client = ""; % Populated on instantiation
    end
    methods
        function obj = Instrument(host)
            obj.host = host;
            obj.client = tcpclient(obj.host,obj.port);
            obj.client.Timeout = obj.timeout / 1000;
        end
        function data = read(obj)
            tStart = datetime("now");
            while (obj.client.NumBytesAvailable == 0)
                pause (obj.readDelay);
                if(seconds(datetime("now") - tStart) > (obj.timeout / 1000)) % Check for timeout
                    error(['Instrument "' obj.host '" timed out on read'])
                end
            end
            data = read(obj.client,obj.client.NumBytesAvailable,"char");
            
            if(data(1) == '#') % Block Data (Let me tell you, debugging this frustrated me for a solid hour)
                lenlen = str2double(data(2));
                datalen = str2double(data(3:3+lenlen-1));
                data = data(lenlen + 3:end);
                Bytes2Go = datalen - length(data); % - 1?
                if(Bytes2Go > 0)
                    data = [data read(obj.client,Bytes2Go,"char")];
                end
            end
        end
        function write(obj,command)
            if (convertCharsToStrings(class(command)) == "string")  % Yay type checking
                command = convertStringsToChars(command);
            end
            if (convertCharsToStrings(class(command)) ~= "char")
                error("Instrument write/query must be a string or char array!")
            end 
            cTemp = [command obj.term];
            write(obj.client,cTemp);
        end
        function data = query(obj,command)
            obj.write(command)
            data = obj.read();
        end
        % TODO: add method to write block data
        function obj = set.timeout(obj,val) % Timeout in ms to client timeout in s
            obj.client.Timeout = val / 1000 ;
        end
    end
end