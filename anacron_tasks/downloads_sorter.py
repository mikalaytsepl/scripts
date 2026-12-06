from pathlib import Path
import os 
import glob
import datetime

USER_NAME = 'mikalay'
DOWNLOADS_PATH = f'/home/{USER_NAME}/Downloads/'
ANACRON_LOG_PATH = "/var/log/anacron_tasks/downloads_sorter.log"
extensions_dict = {
    'Documents': ['.pdf', '.doc', '.docx', '.txt', '.xls', '.xlsx', '.ppt', '.pptx'],
    'Music': ['.mp3', '.wav', '.flac', '.aac', '.ogg'],
    'Videos': ['.mp4', '.avi', '.mkv', '.mov', '.wmv'],
    'disk_images': ['.iso', '.img', '.dmg'],
    'Pictures': ['.jpg', '.jpeg', '.png', '.gif', '.bmp', '.tiff', ".svg"],
    'data_files': ['.csv', '.json', '.xml', '.yaml', '.yml'],
    'code_files': ['.py', '.js', '.html', '.css', '.java', '.c', '.cpp', '.rb', '.php'],
    'archives': ['.zip', '.rar', '.tar', '.gz', '.7z']
}

for sorting_dir_name in extensions_dict.keys():
    os.makedirs(os.path.join(DOWNLOADS_PATH, sorting_dir_name), exist_ok=True)

try:
    files_repositioned = 0
    for sorting_dir_name, extensions in extensions_dict.items(): 
        for extension in extensions:
            for file_path in glob.glob(os.path.join(DOWNLOADS_PATH, f'*{extension}'), recursive=False):
                if os.path.isfile(file_path):
                    destination_dir = os.path.join(DOWNLOADS_PATH, sorting_dir_name)
                    destination_path = os.path.join(destination_dir, os.path.basename(file_path))
                    os.rename(file_path, destination_path)
                    files_repositioned += 1
    with open(ANACRON_LOG_PATH, "a") as logfile:
        logfile.write(f"{datetime.datetime.now().strftime("%Y-%m-%d")}: downloads sorter finished successfully, {files_repositioned} file(s) repositioned.\n") 

    
except Exception: 
    with open(ANACRON_LOG_PATH, "a") as logfile:
        logfile.write(f"{datetime.datetime.now().strftime("%Y-%m-%d")}: downloads sorter finished with issues, {files_repositioned} file(s) repositioned.\n")