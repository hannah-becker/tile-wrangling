#Script to download data for REM generation
#This script will download the raw orthophoto tiles. It'll download several 100 MB of data.


# requirements ----
library(terra)


# Download needed tiles from opengeodata.nrw.de ----

# check needed tile numbers here: https://www.bezreg-koeln.nrw.de/geobasis-nrw/produkte-und-dienste/luftbild-und-satellitenbildinformationen/aktuelle-luftbild-und-0

#download links follow this format:
#https://www.opengeodata.nrw.de/produkte/geobasis/hm/dgm1_tiff/dgm1_tiff/dgm1_32_417_5723_1_nw_2025.tif
#available years are 2024 2025.

#needed tiles are in ranges 32_417 to 32_454 and 5722 to 5729
x <- paste0("32_", c(417:454))
y <- as.character(c(5722:5729))
tile_num <- c()
for (i in 1:length(x)) {
  temp <- paste0(x[i], "_", y)
  tile_num <- append(tile_num, temp)
}

#easiest way I've found to handle the 2024 vs 2025 issue is to try one and if that fails, try the other. Unfortunately we can't just run both and let one fail bc it'll overwrite the existing file before failing if the first one worked but the second one didn't.

tiles <- data.frame(tile_num)
tiles$url24 <- paste0("https://www.opengeodata.nrw.de/produkte/geobasis/hm/dgm1_tiff/dgm1_tiff/dgm1_", tiles$tile_num, "_1_nw_2024.tif")
tiles$url25 <- paste0("https://www.opengeodata.nrw.de/produkte/geobasis/hm/dgm1_tiff/dgm1_tiff/dgm1_", tiles$tile_num, "_1_nw_2025.tif")

options(timeout = max(300, getOption("timeout"))) #defaults to 60s otherwise, might not be enough depending on the wifi/lan situation.

#make sure the landing zone is prepped:
if (!dir.exists("./raw_data")){
  dir.create("./raw_data")
}


# for loop time, wheeee ----

for (i in 1:length(tiles$tile_num)){
  if (class(try(
    download.file(
      tiles$url24[i], 
      destfile = paste0("./raw_data/", tiles$tile_num[i], ".tif"), quiet = TRUE, mode = "wb"
    )
  ) #if the first link throws up a try error it'll try the second link instead of failing and aborting the entire for loop
  ) == "try-error"){
    download.file(
      tiles$url25[i], 
      destfile = paste0("./raw_data/", tiles$tile_num[i], ".tif"), quiet = TRUE, mode = "wb")
  }
}


# merge tiles to one big file ----
rast <- vrt(list.files("raw_data", pattern = "\\.tif$", full.names = TRUE))

#also check if this folder exists already
if (!dir.exists("./data")){
  dir.create("./data")
}

writeRaster(rast, "data/DGM.tif")

