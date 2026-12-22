import adsk.core, adsk.fusion, traceback
import time
import math


def updatefixedview(index, app, camera):
    # Top, Bottom, Front, Back, Left, Right, IsoTopLeft, IsoTopRight, IsoBottomLeft, IsoBottomRight
    match index:
        case 1:
            camera.viewOrientation = adsk.core.ViewOrientations.TopViewOrientation
        case 2:
            camera.viewOrientation = adsk.core.ViewOrientations.BottomViewOrientation
        case 3:
            camera.viewOrientation = adsk.core.ViewOrientations.FrontViewOrientation
        case 4:
            camera.viewOrientation = adsk.core.ViewOrientations.BackViewOrientation
        case 5:
            camera.viewOrientation = adsk.core.ViewOrientations.LeftViewOrientation
        case 6:
            camera.viewOrientation = adsk.core.ViewOrientations.RightViewOrientation
        case 7:
            camera.viewOrientation = adsk.core.ViewOrientations.IsoTopLeftViewOrientation
        case 8:
            camera.viewOrientation = adsk.core.ViewOrientations.IsoTopRightViewOrientation
        case 9:
            camera.viewOrientation = adsk.core.ViewOrientations.IsoBottomLeftViewOrientation
        case 10:
            camera.viewOrientation = adsk.core.ViewOrientations.IsoBottomRightViewOrientation

    app.activeViewport.camera = camera
    adsk.doEvents()
    app.activeViewport.refresh()


def updatespecificview(eye, target, up, app, camera):
    camera.eye = adsk.core.Point3D.create(eye[0], eye[1], eye[2])
    camera.target = adsk.core.Point3D.create(target[0], target[1], target[2])
    camera.up = adsk.core.Vector3D.create(up[0], up[1], up[2])

    app.activeViewport.camera = camera
    adsk.doEvents()
    app.activeViewport.refresh()

def updatefromindex(index, app, camera):
    match index:
        case '0':
            return
        case '1':
            angle = math.radians(1)
            axis = adsk.core.Vector3D.create(0, 0, 1)
        case '2':
            angle = math.radians(-1)
            axis = adsk.core.Vector3D.create(0, 0, 1)
        case '3':
            angle = math.radians(1)
            axis = adsk.core.Vector3D.create(0, 1, 0)
        case '4':
            angle = math.radians(-1)
            axis = adsk.core.Vector3D.create(0, 1, 0)
        case '5':
            angle = math.radians(1)
            axis = adsk.core.Vector3D.create(1, 0, 0)
        case '6':
            angle = math.radians(-1)
            axis = adsk.core.Vector3D.create(1, 0, 0)
        case '7':
            angle = math.radians(2)
            axis = adsk.core.Vector3D.create(0, 0, 1)

    eye = camera.eye.copy()
    rotation = adsk.core.Matrix3D.create()
    rotation.setToRotation(angle, axis, camera.target)
    for i in range(90):
        eye.transformBy(rotation)
        updatespecificview([eye.x, eye.y, eye.z], target=[0, 0, 0], up=[0, 0, 1], app=app, camera=camera)
        time.sleep(0.01)

def main():
    ui = None

    try:
        app = adsk.core.Application.get()
        ui = app.userInterface

        camera = app.activeViewport.camera
        camera.isSmoothTransition = False
        camera.isFitView = True

        # for i in range(5):
        #     updatefixedview(i+1, app, camera)
        #     time.sleep(2)

        for i in range(200):
            file = open('C:/Users/dshar/OneDrive - University of Cambridge/Documents/JRF/CubeNets/PythonScripts/FusionAPI/file.txt', 'r')
            char = file.read(1)
            file.close()
            updatefromindex(char, app, camera)
            time.sleep(0.5)
        ui.messageBox(char)

    except:
        if ui:
            ui.messageBox('Failed:\n{}'.format(traceback.format_exc()))


main()