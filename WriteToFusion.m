function WriteToFusion(character)
    fileID = fopen('PythonScripts\FusionAPI\file.txt','w');
    fprintf(fileID,character);
    fclose(fileID);
    pause(0.6);
    fileID = fopen('PythonScripts\FusionAPI\file.txt','w');
    fprintf(fileID,'0');
    fclose(fileID);
end