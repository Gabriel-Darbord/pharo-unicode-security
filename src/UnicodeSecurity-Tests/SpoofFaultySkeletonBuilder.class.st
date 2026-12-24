"
I forget the order in which text is shown. `SpoofPlantedFaultTest` checks that the other tests find it.
"
Class {
	#name : 'SpoofFaultySkeletonBuilder',
	#superclass : 'SpoofSkeletonBuilder',
	#category : 'UnicodeSecurity-Tests-Faults',
	#package : 'UnicodeSecurity-Tests',
	#tag : 'Faults'
}

{ #category : 'accessing' }
SpoofFaultySkeletonBuilder >> skeletonOf: aString [

	^ self internalSkeletonOf: aString
]
