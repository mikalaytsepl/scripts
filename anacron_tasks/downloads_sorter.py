from pathlib import Path
import os 
import glob

USER_NAME = 'miko'
USER_HOME = f'/home/{USER_NAME}'
DOWNLOADS_PATH = f'/home/{USER_NAME}/Downloads/'
extensions_dict = {
    'Documents': ['.pdf', '.doc', '.docx', '.txt', '.xls', '.xlsx', '.ppt', '.pptx'],
    'Music': ['.mp3', '.wav', '.flac', '.aac', '.ogg'],
    'Videos': ['.mp4', '.avi', '.mkv', '.mov', '.wmv'],
    'disk_images': ['.iso', '.img', '.dmg'],
    'Pictures': ['.jpg', '.jpeg', '.png', '.gif', '.bmp', '.tiff'],
    'data_files': ['.csv', '.json', '.xml', '.yaml', '.yml'],
    'code_files': ['.py', '.js', '.html', '.css', '.java', '.c', '.cpp', '.rb', '.php'],
    'archives': ['.zip', '.rar', '.tar', '.gz', '.7z']
}

for sorting_dir_name in extensions_dict.keys():
    os.makedirs(os.path.join(DOWNLOADS_PATH, sorting_dir_name), exist_ok=True)


for sorting_dir_name, extensions in extensions_dict.items(): 
    for extension in extensions: 
        for file_path in glob.glob(os.path.join(DOWNLOADS_PATH, f'*{extension}'), recursive=False):
            if os.path.isfile(file_path):
                destination_dir = os.path.join(DOWNLOADS_PATH, sorting_dir_name)
                destination_path = os.path.join(destination_dir, os.path.basename(file_path))
                os.rename(file_path, destination_path)